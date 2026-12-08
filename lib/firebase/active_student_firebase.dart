import 'package:cloud_firestore/cloud_firestore.dart';

class EnrolledStudentsFirebase {
  EnrolledStudentsFirebase({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get students =>
      _db.collection('students');
  CollectionReference<Map<String, dynamic>> get centres =>
      _db.collection('offline_centres');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchStudents() =>
      students.snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCentres() =>
      centres.snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchStudent(String id) =>
      students.doc(id).snapshots();

  /// Deletes a student and the attendance records stored beneath that student.
  /// The student document is removed last so its related attendance is cleaned up
  /// before the live enrolled-student stream updates.
  Future<void> deleteStudent(String studentDocId) async {
    final studentRef = students.doc(studentDocId);
    final attendance = attendanceForStudent(studentDocId);

    // Firestore does not cascade-delete subcollections. Delete attendance in
    // batches so students with long attendance histories are handled safely.
    while (true) {
      final page = await attendance.limit(450).get();
      if (page.docs.isEmpty) break;

      final batch = _db.batch();
      for (final record in page.docs) {
        batch.delete(record.reference);
      }
      await batch.commit();
    }

    await studentRef.delete();
  }


  // Each attendance record belongs to one student document and one calendar day.
  // Path: students/{studentDocId}/attendance/{yyyy-MM-dd}
  CollectionReference<Map<String, dynamic>> attendanceForStudent(
      String studentDocId,
      ) =>
      students.doc(studentDocId).collection('attendance');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchAttendanceForMonth({
    required String studentDocId,
    required int year,
    required int month,
  }) {
    final monthKey = '$year-${month.toString().padLeft(2, '0')}';
    return attendanceForStudent(studentDocId)
        .where('monthKey', isEqualTo: monthKey)
        .snapshots();
  }

  Future<void> saveAttendance({
    required String studentDocId,
    required DateTime date,
    required String status,
  }) async {
    const allowedStatuses = {'present', 'absent', 'leave'};
    if (!allowedStatuses.contains(status)) {
      throw ArgumentError('Invalid attendance status.');
    }

    final day = DateTime(date.year, date.month, date.day);
    final dateKey =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final monthKey = '${day.year}-${day.month.toString().padLeft(2, '0')}';

    await attendanceForStudent(studentDocId).doc(dateKey).set({
      'studentDocId': studentDocId,
      'dateKey': dateKey,
      'monthKey': monthKey,
      'date': Timestamp.fromDate(day),
      'status': status,
      'markedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteAttendance({
    required String studentDocId,
    required DateTime date,
  }) async {
    final day = DateTime(date.year, date.month, date.day);
    final dateKey =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    await attendanceForStudent(studentDocId).doc(dateKey).delete();
  }

  Future<void> recordPayment({
    required String studentDocId,
    required double amount,
    required DateTime paymentDate,
    required String method,
    required String note,
  }) async {
    if (amount <= 0) throw ArgumentError('Payment must be greater than zero.');
    final ref = students.doc(studentDocId);
    await _db.runTransaction((tx) async {
      final snapshot = await tx.get(ref);
      if (!snapshot.exists) throw StateError('Student record not found.');
      final data = snapshot.data() ?? <String, dynamic>{};
      final monthlyFee = _number(data['monthlyFee']);
      if (monthlyFee <= 0) throw StateError('Student monthly fee is invalid.');

      final enrollment = _date(data['enrollmentDate']) ?? _date(data['createdAt']) ?? DateTime.now();
      final now = DateTime(paymentDate.year, paymentDate.month, paymentDate.day);
      final periods = _normalisePeriods(data, enrollment, monthlyFee, now);
      var remaining = amount;
      final paymentId = DateTime.now().microsecondsSinceEpoch.toString();
      final payment = <String, dynamic>{
        'id': paymentId,
        'amount': amount,
        'date': Timestamp.fromDate(now),
        'method': method,
        'note': note.trim(),
      };

      // Allocate the payment to the oldest outstanding fee period first.
      for (final period in periods) {
        if (remaining <= 0.000001) break;
        final due = _number(period['amountDue']);
        final paid = _number(period['amountPaid']);
        final balance = (due - paid).clamp(0, double.infinity).toDouble();
        if (balance <= 0) continue;
        final applied = remaining < balance ? remaining : balance;
        period['amountPaid'] = paid + applied;
        final history = List<Map<String, dynamic>>.from(
          (period['payments'] as List? ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
        );
        history.add({...payment, 'amount': applied, 'appliedAmount': applied});
        period['payments'] = history;
        period['status'] = _periodStatus(period, now);
        remaining -= applied;
      }

      // Any remainder is advance credit. Keep monthly periods visible and consume
      // the credit against future periods as those periods are generated.
      var guard = 0;
      while (remaining > 0.000001 && guard++ < 240) {
        final last = periods.isEmpty ? null : periods.last;
        final start = last == null
            ? DateTime(enrollment.year, enrollment.month, enrollment.day)
            : (_date(last['endDate']) ?? now).add(const Duration(days: 1));
        final end = _addMonthsClamped(start, 1);
        final applied = remaining < monthlyFee ? remaining : monthlyFee;
        periods.add({
          'periodId': '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}',
          'startDate': Timestamp.fromDate(start),
          'endDate': Timestamp.fromDate(end),
          'amountDue': monthlyFee,
          'amountPaid': applied,
          'status': applied >= monthlyFee ? 'Paid' : (now.isAfter(end) ? 'Overdue' : 'Partial'),
          'payments': [{...payment, 'amount': applied, 'appliedAmount': applied}],
          'createdAt': Timestamp.fromDate(DateTime.now()),
        });
        remaining -= applied;
      }

      final advanceCredit = remaining > 0.000001 ? remaining : 0.0;
      // Add any carried-forward credit to future periods on each later refresh/payment.
      final current = _currentPeriodIndex(periods, now);
      final currentPeriod = current >= 0 ? periods[current] : periods.last;
      final currentDue = _number(currentPeriod['amountDue']);
      final currentPaid = _number(currentPeriod['amountPaid']);
      final currentBalance = (currentDue - currentPaid).clamp(0, double.infinity).toDouble();
      final nextDue = _date(currentPeriod['endDate']) ?? _addMonthsClamped(enrollment, 1);
      final allPayments = List<Map<String, dynamic>>.from(
        (data['paymentHistory'] as List? ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
      )..add(payment);

      tx.update(ref, {
        'feePeriods': periods,
        'paymentHistory': allPayments,
        'advanceCredit': advanceCredit,
        'currentFeeStatus': currentBalance <= 0.000001 ? 'Paid' : (now.isAfter(_date(currentPeriod['endDate']) ?? now) ? 'Overdue' : (currentPaid > 0 ? 'Partial' : 'Unpaid')),
        'currentFeePaid': currentPaid,
        'currentFeeRemaining': currentBalance,
        'nextFeeDueDate': Timestamp.fromDate(nextDue),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> refreshFeePeriods(String studentDocId) async {
    final ref = students.doc(studentDocId);
    await _db.runTransaction((tx) async {
      final snapshot = await tx.get(ref);
      if (!snapshot.exists) return;
      final data = snapshot.data() ?? <String, dynamic>{};
      final monthlyFee = _number(data['monthlyFee']);
      final enrollment = _date(data['enrollmentDate']) ?? _date(data['createdAt']);
      if (monthlyFee <= 0 || enrollment == null) return;
      final today = DateTime.now();
      final periods = _normalisePeriods(data, enrollment, monthlyFee, today);
      for (final p in periods) { p['status'] = _periodStatus(p, today); }
      final index = _currentPeriodIndex(periods, today);
      final p = periods[index < 0 ? periods.length - 1 : index];
      final due = _number(p['amountDue']);
      final paid = _number(p['amountPaid']);
      final end = _date(p['endDate']) ?? today;
      tx.update(ref, {
        'feePeriods': periods,
        'currentFeeStatus': due - paid <= 0.000001 ? 'Paid' : (today.isAfter(end) ? 'Overdue' : (paid > 0 ? 'Partial' : 'Unpaid')),
        'currentFeePaid': paid,
        'currentFeeRemaining': (due - paid).clamp(0, double.infinity).toDouble(),
        'nextFeeDueDate': Timestamp.fromDate(end),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  List<Map<String, dynamic>> _normalisePeriods(Map<String, dynamic> data, DateTime enrollment, double monthlyFee, DateTime today) {
    final raw = data['feePeriods'];
    final periods = <Map<String, dynamic>>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          final p = Map<String, dynamic>.from(item);
          p['amountDue'] = _number(p['amountDue'] ?? p['monthlyFee'] ?? monthlyFee);
          p['amountPaid'] = _number(p['amountPaid'] ?? p['paidAmount']);
          p['payments'] = List<Map<String, dynamic>>.from((p['payments'] as List? ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
          final periodStart = _date(p['startDate']);
          if ((p['periodId'] ?? '').toString().isEmpty && periodStart != null) {
            p['periodId'] = '${periodStart.year}-${periodStart.month.toString().padLeft(2, '0')}-${periodStart.day.toString().padLeft(2, '0')}';
          }
          periods.add(p);
        }
      }
    }
    if (periods.isEmpty) {
      var start = DateTime(enrollment.year, enrollment.month, enrollment.day);
      final recordedInitialAmount = _number(data['initialPaymentAmount']);
      final initialPaid = data['initialFeePaid'] == true ||
          data['currentFeeStatus']?.toString() == 'Paid' || recordedInitialAmount > 0
          ? (recordedInitialAmount > 0 ? recordedInitialAmount : monthlyFee)
          : 0.0;
      var first = true;
      var guard = 0;
      while (!start.isAfter(today) && guard++ < 240) {
        final end = _addMonthsClamped(start, 1);
        periods.add({
          'periodId': '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}',
          'startDate': Timestamp.fromDate(start),
          'endDate': Timestamp.fromDate(end),
          'amountDue': monthlyFee,
          'amountPaid': first ? initialPaid.clamp(0, monthlyFee).toDouble() : 0.0,
          'payments': <Map<String, dynamic>>[],
          'status': 'Unpaid',
        });
        first = false;
        start = end.add(const Duration(days: 1));
      }
    }
    periods.sort((a,b) => (_date(a['startDate']) ?? DateTime(1970)).compareTo(_date(b['startDate']) ?? DateTime(1970)));
    // Ensure a current period exists, including when a payment arrives before the next period was created.
    var guard = 0;
    while (periods.isNotEmpty && today.isAfter(_date(periods.last['endDate']) ?? today) && guard++ < 240) {
      final start = (_date(periods.last['endDate']) ?? today).add(const Duration(days: 1));
      final end = _addMonthsClamped(start, 1);
      periods.add({'periodId': '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}', 'startDate': Timestamp.fromDate(start), 'endDate': Timestamp.fromDate(end), 'amountDue': monthlyFee, 'amountPaid': 0.0, 'payments': <Map<String, dynamic>>[], 'status': 'Unpaid'});
    }
    return periods;
  }

  int _currentPeriodIndex(List<Map<String, dynamic>> periods, DateTime date) {
    for (var i = 0; i < periods.length; i++) {
      final start = _date(periods[i]['startDate']);
      final end = _date(periods[i]['endDate']);
      if (start != null && end != null && !date.isBefore(start) && !date.isAfter(end)) return i;
    }
    return periods.isEmpty ? -1 : periods.length - 1;
  }

  String _periodStatus(Map<String, dynamic> p, DateTime today) {
    final due = _number(p['amountDue']);
    final paid = _number(p['amountPaid']);
    final end = _date(p['endDate']) ?? today;
    if (paid >= due - 0.000001) return 'Paid';
    if (today.isAfter(end)) return 'Overdue';
    return paid > 0 ? 'Partial' : 'Unpaid';
  }

  static double _number(dynamic value) => value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
  static DateTime? _date(dynamic value) {
    if (value is Timestamp) return DateTime(value.toDate().year, value.toDate().month, value.toDate().day);
    if (value is DateTime) return DateTime(value.year, value.month, value.day);
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['_seconds'] is num) return DateTime.fromMillisecondsSinceEpoch((value['_seconds'] as num).toInt() * 1000);
    return null;
  }

  static DateTime _addMonthsClamped(DateTime date, int months) {
    final monthIndex = date.month - 1 + months;
    final year = date.year + monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, date.day > lastDay ? lastDay : date.day);
  }
}