import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../firebase/active_student_firebase.dart';

class EnrolledStudentsController extends GetxController {
  EnrolledStudentsController({EnrolledStudentsFirebase? service})
      : _service = service ?? EnrolledStudentsFirebase();

  final EnrolledStudentsFirebase _service;

  final students = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final centres = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final selectedCentreId = RxnString();
  final searchController = TextEditingController();
  final searchQuery = ''.obs;
  final unpaidOnly = false.obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final deletingStudentIds = <String>{}.obs;

  StreamSubscription? _studentsSub;
  StreamSubscription? _centresSub;

  static const allCentresValue = '__all_centres__';

  @override
  void onInit() {
    super.onInit();
    _studentsSub = _service.watchStudents().listen((snapshot) {
      students.assignAll(snapshot.docs);
      isLoading.value = false;
      errorMessage.value = '';
    }, onError: (Object e) {
      isLoading.value = false;
      errorMessage.value =
      'Could not load students. Check Firebase rules and connection.';
    });

    _centresSub = _service.watchCentres().listen((snapshot) {
      centres.assignAll(snapshot.docs);
    }, onError: (_) {});

    searchController.addListener(
          () => searchQuery.value = searchController.text.trim().toLowerCase(),
    );
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> get filteredStudents {
    final query = searchQuery.value;
    final centreId = selectedCentreId.value;
    final result = students.where((doc) {
      final d = doc.data();
      if (centreId != null &&
          centreId != allCentresValue &&
          (d['centreId'] ?? '').toString() != centreId) {
        return false;
      }
      if (unpaidOnly.value && !_hasOutstanding(d)) return false;
      if (query.isEmpty) return true;

      final searchable = [
        d['fullName'],
        d['studentName'],
        d['studentPhone'],
        d['phone'],
        d['studentId'],
        doc.id,
        d['batchName'],
        d['batch'],
        d['className'],
        d['subjects'] is List
            ? (d['subjects'] as List).join(' ')
            : d['subjects'],
      ].map((e) => (e ?? '').toString().toLowerCase()).join(' ');

      return searchable.contains(query);
    }).toList();

    result.sort(
          (a, b) => _name(a.data()).compareTo(_name(b.data())),
    );
    return result;
  }

  double get totalOutstanding => filteredStudents.fold<double>(
    0,
        (sum, doc) => sum + _outstanding(doc.data()),
  );

  int get activeStudentCount =>
      students.where((doc) => doc.data()['isActive'] != false).length;

  int get unpaidStudentCount =>
      students.where((doc) => _hasOutstanding(doc.data())).length;

  static double _number(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

  static double _outstanding(Map<String, dynamic> data) {
    final raw = data['feePeriods'];
    if (raw is List && raw.isNotEmpty) {
      return raw.whereType<Map>().fold<double>(
        0,
            (sum, p) =>
        sum +
            (_number(p['amountDue'] ?? p['monthlyFee']) -
                _number(p['amountPaid'] ?? p['paidAmount']))
                .clamp(0, double.infinity)
                .toDouble(),
      );
    }

    final currentRemaining = data['currentFeeRemaining'];
    if (currentRemaining is num) {
      return currentRemaining.toDouble().clamp(0, double.infinity).toDouble();
    }

    final fee = _number(data['monthlyFee']);
    final paid = _number(data['initialPaymentAmount']);
    return (fee - paid).clamp(0, double.infinity).toDouble();
  }

  static bool _hasOutstanding(Map<String, dynamic> data) =>
      _outstanding(data) > 0.000001;

  static bool hasOutstandingForView(Map<String, dynamic> data) =>
      _hasOutstanding(data);

  static double outstandingForView(Map<String, dynamic> data) =>
      _outstanding(data);

  void selectCentre(String? value) {
    selectedCentreId.value = value == allCentresValue ? null : value;
  }

  Future<void> refreshFees(String studentDocId) =>
      _service.refreshFeePeriods(studentDocId);

  Future<void> deleteStudent(String studentDocId) async {
    if (deletingStudentIds.contains(studentDocId)) return;

    deletingStudentIds.add(studentDocId);
    try {
      await _service.deleteStudent(studentDocId);

      // Remove immediately from the local list; the Firestore stream will
      // subsequently confirm the same change for every active list/filter.
      students.removeWhere((doc) => doc.id == studentDocId);

      Get.snackbar(
        'Student deleted',
        'The student has been removed from enrolments, centre and batch lists.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE8F5E9),
        colorText: const Color(0xFF24532A),
      );
    } catch (error) {
      Get.snackbar(
        'Could not delete student',
        'Please check your connection and Firestore permissions, then try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFCE8E6),
        colorText: const Color(0xFF8A1C13),
      );
    } finally {
      deletingStudentIds.remove(studentDocId);
    }
  }

  @override
  void onClose() {
    _studentsSub?.cancel();
    _centresSub?.cancel();
    searchController.dispose();
    super.onClose();
  }

  static String _name(Map<String, dynamic> d) =>
      (d['fullName'] ?? d['studentName'] ?? '').toString().toLowerCase();
}

class StudentFeeController extends GetxController {
  StudentFeeController({
    required this.studentDocId,
    EnrolledStudentsFirebase? service,
  }) : _service = service ?? EnrolledStudentsFirebase();

  final String studentDocId;
  final EnrolledStudentsFirebase _service;

  final amountController = TextEditingController();
  final noteController = TextEditingController();
  final selectedMethod = 'Cash'.obs;
  final isSaving = false.obs;
  final errorMessage = ''.obs;

  Future<void> recordPayment() async {
    final amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) {
      errorMessage.value = 'Enter an amount greater than ₹0.';
      return;
    }

    isSaving.value = true;
    errorMessage.value = '';
    try {
      await _service.recordPayment(
        studentDocId: studentDocId,
        amount: amount,
        paymentDate: DateTime.now(),
        method: selectedMethod.value,
        note: noteController.text.trim(),
      );
      amountController.clear();
      noteController.clear();
      Get.snackbar(
        'Payment recorded',
        'Payment was allocated to the oldest outstanding fee first.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE8F5E9),
        colorText: const Color(0xFF24532A),
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Bad state: ', '');
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    amountController.dispose();
    noteController.dispose();
    super.onClose();
  }
}

/// Attendance is kept in a separate controller so the existing enrolment and
/// fee controller behaviour remains independent and unchanged.
class StudentAttendanceController extends GetxController {
  StudentAttendanceController({
    required this.studentDocId,
    EnrolledStudentsFirebase? service,
  }) : _service = service ?? EnrolledStudentsFirebase();

  final String studentDocId;
  final EnrolledStudentsFirebase _service;

  final Rx<DateTime> selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  ).obs;

  final RxMap<String, Map<String, dynamic>> attendanceByDate =
      <String, Map<String, dynamic>>{}.obs;

  final isLoading = true.obs;
  final isSaving = false.obs;
  final savingDateKey = RxnString();
  final errorMessage = ''.obs;

  StreamSubscription? _attendanceSubscription;
  int _watchGeneration = 0;

  static const List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void onInit() {
    super.onInit();
    unawaited(_watchSelectedMonth());
  }

  String get monthTitle {
    final month = selectedMonth.value;
    return '${monthNames[month.month - 1]} ${month.year}';
  }

  bool get canGoToNextMonth {
    final selected = selectedMonth.value;
    final now = DateTime.now();
    return selected.year < now.year ||
        (selected.year == now.year && selected.month < now.month);
  }

  int get presentCount => _count('present');
  int get absentCount => _count('absent');
  int get leaveCount => _count('leave');

  int _count(String status) => attendanceByDate.values
      .where((entry) => (entry['status'] ?? '').toString() == status)
      .length;

  String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String? statusFor(DateTime date) =>
      attendanceByDate[dateKey(date)]?['status']?.toString();

  bool isFutureDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return day.isAfter(today);
  }

  void previousMonth() {
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month - 1, 1);
    unawaited(_watchSelectedMonth());
  }

  void nextMonth() {
    if (!canGoToNextMonth) return;
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month + 1, 1);
    unawaited(_watchSelectedMonth());
  }

  Future<void> _watchSelectedMonth() async {
    final generation = ++_watchGeneration;
    await _attendanceSubscription?.cancel();
    if (generation != _watchGeneration) return;

    final month = selectedMonth.value;
    isLoading.value = true;
    errorMessage.value = '';
    attendanceByDate.clear();

    _attendanceSubscription = _service
        .watchAttendanceForMonth(
      studentDocId: studentDocId,
      year: month.year,
      month: month.month,
    )
        .listen((snapshot) {
      if (generation != _watchGeneration) return;

      final records = <String, Map<String, dynamic>>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final key = (data['dateKey'] ?? doc.id).toString();
        records[key] = data;
      }

      attendanceByDate.assignAll(records);
      isLoading.value = false;
      errorMessage.value = '';
    }, onError: (Object error) {
      if (generation != _watchGeneration) return;
      isLoading.value = false;
      errorMessage.value =
      'Could not load attendance. Check Firestore rules and connection.';
    });
  }

  Future<void> markAttendance(DateTime date, String status) async {
    if (isFutureDate(date) || isSaving.value) return;

    isSaving.value = true;
    savingDateKey.value = dateKey(date);
    errorMessage.value = '';
    try {
      await _service.saveAttendance(
        studentDocId: studentDocId,
        date: date,
        status: status,
      );
      Get.snackbar(
        'Attendance saved',
        '${status[0].toUpperCase()}${status.substring(1)} attendance recorded.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE8F5E9),
        colorText: const Color(0xFF24532A),
        margin: const EdgeInsets.all(12),
      );
    } catch (error) {
      errorMessage.value = error.toString();
      Get.snackbar(
        'Could not save attendance',
        'Please check your connection and Firestore permissions.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFCE8E6),
        colorText: const Color(0xFF8A1C13),
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isSaving.value = false;
      savingDateKey.value = null;
    }
  }

  Future<void> clearAttendance(DateTime date) async {
    if (isFutureDate(date) || isSaving.value) return;

    isSaving.value = true;
    savingDateKey.value = dateKey(date);
    errorMessage.value = '';
    try {
      await _service.deleteAttendance(
        studentDocId: studentDocId,
        date: date,
      );
      Get.snackbar(
        'Attendance cleared',
        'The date is now unmarked.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFF4EBDD),
        colorText: const Color(0xFF704321),
        margin: const EdgeInsets.all(12),
      );
    } catch (error) {
      errorMessage.value = error.toString();
      Get.snackbar(
        'Could not clear attendance',
        'Please check your connection and Firestore permissions.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFCE8E6),
        colorText: const Color(0xFF8A1C13),
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isSaving.value = false;
      savingDateKey.value = null;
    }
  }

  @override
  void onClose() {
    _attendanceSubscription?.cancel();
    super.onClose();
  }
}