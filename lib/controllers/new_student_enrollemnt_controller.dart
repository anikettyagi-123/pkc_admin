import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../firebase/new_student_enroll_firebase.dart';

class StudentEnrollmentController extends GetxController {
  StudentEnrollmentController({StudentEnrollmentFirebase? service})
      : _service = service ?? StudentEnrollmentFirebase();

  final StudentEnrollmentFirebase _service;
  final formKey = GlobalKey<FormState>();

  final studentName = TextEditingController();
  final studentPhone = TextEditingController();
  final parentPhone = TextEditingController();
  final address = TextEditingController();
  final monthlyFee = TextEditingController();
  final initialPaymentAmount = TextEditingController();

  final centres = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final activeVouchers = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final selectedVoucherId = RxnString();
  final selectedCentreId = RxnString();
  final selectedCentre = Rxn<Map<String, dynamic>>();
  final selectedClass = RxnString();
  final selectedStream = RxnString();
  final selectedSubjects = <String>[].obs;
  final selectedBatchName = RxnString();
  final selectedFacultyIndex = RxnInt();
  final isInitialFeePaid = false.obs;
  final isSubmitting = false.obs;
  final isLoadingCentre = false.obs;
  final errorMessage = ''.obs;

  double get originalBatchFee {
    final value = selectedBatch?['monthlyFee'];
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic>? get selectedVoucher {
    final id = selectedVoucherId.value;
    if (id == null) return null;
    return activeVouchers.firstWhereOrNull((doc) => doc.id == id)?.data();
  }

  double get selectedDiscount {
    final raw = selectedVoucher?['amount'];
    final amount = raw is num ? raw.toDouble() : double.tryParse(raw?.toString() ?? '') ?? 0;
    return amount.clamp(0.0, originalBatchFee).toDouble();
  }

  double get finalMonthlyFee => (originalBatchFee - selectedDiscount).clamp(0.0, double.infinity).toDouble();

  void chooseVoucher(String? id) {
    selectedVoucherId.value = id;
    monthlyFee.text = finalMonthlyFee.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '');
    if (monthlyFee.text.isEmpty) monthlyFee.text = '0';
  }

  void _refreshFeeFromSelection() {
    monthlyFee.text = finalMonthlyFee.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '');
  }

  static const classOptions = ['8th', '9th', '10th', '11th', '12th'];
  static const streamOptions = ['Science', 'Commerce'];

  bool get needsStream =>
      selectedClass.value == '11th' || selectedClass.value == '12th';

  @override
  void onInit() {
    super.onInit();
    _service.watchActiveCentres().listen(
          (snap) => centres.assignAll(snap.docs),
      onError: (_) =>
      errorMessage.value = 'Could not load centres. Check Firestore rules.',
    );
    _service.watchActiveVouchers().listen(
          (snap) => activeVouchers.assignAll(snap.docs),
      onError: (_) => errorMessage.value =
      'Could not load discount vouchers. Check Firestore rules.',
    );
  }

  /// Clears only the in-memory form state. It does not delete or modify
  /// any student record already saved in Firestore.
  void resetForm() {
    studentName.clear();
    studentPhone.clear();
    parentPhone.clear();
    address.clear();
    monthlyFee.clear();
    selectedVoucherId.value = null;
    initialPaymentAmount.clear();

    selectedCentreId.value = null;
    selectedCentre.value = null;
    selectedClass.value = null;
    selectedStream.value = null;
    selectedSubjects.clear();
    selectedBatchName.value = null;
    selectedFacultyIndex.value = null;

    isInitialFeePaid.value = false;
    isSubmitting.value = false;
    isLoadingCentre.value = false;
    errorMessage.value = '';

    // Reset visible FormField validation and dropdown state.
    formKey.currentState?.reset();
  }

  List<Map<String, dynamic>> get allBatches {
    final raw = selectedCentre.value?['batches'];
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  List<Map<String, dynamic>> get batches => allBatches.where((b) {
    if (selectedClass.value == null) return false;

    final classes = _stringList(b['classes']);
    if (!classes.contains(selectedClass.value)) return false;

    if (needsStream) {
      final streams = _stringList(b['streams']);
      if (selectedStream.value == null ||
          !streams.contains(selectedStream.value)) {
        return false;
      }
    }

    final subjects = _stringList(b['subjects']);
    return selectedSubjects.isEmpty ||
        selectedSubjects.every(subjects.contains);
  }).toList();

  List<Map<String, dynamic>> get faculty {
    final raw = selectedCentre.value?['faculty'];
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((f) {
      final subjects = _stringList(f['subjects']);
      return selectedSubjects.isEmpty ||
          selectedSubjects.any(subjects.contains);
    }).toList();
  }

  List<String> get availableSubjects {
    final raw = selectedCentre.value?['subjects'];
    final all = raw is List
        ? raw.map((e) => e.toString()).toList()
        : <String>[];

    if (!needsStream) return all;

    if (selectedStream.value == 'Science') {
      const allowed = {
        'Physics',
        'Chemistry',
        'Mathematics',
        'Biology',
        'English',
        'Computer Science',
      };
      return all.where(allowed.contains).toList();
    }

    if (selectedStream.value == 'Commerce') {
      const allowed = {
        'Accountancy',
        'Business Studies',
        'Economics',
        'English',
        'Mathematics',
        'Computer Science',
      };
      return all.where(allowed.contains).toList();
    }

    return [];
  }

  Future<void> selectCentre(String? id) async {
    selectedCentreId.value = id;
    selectedCentre.value = null;
    selectedClass.value = null;
    selectedStream.value = null;
    selectedSubjects.clear();
    selectedBatchName.value = null;
    selectedFacultyIndex.value = null;
    monthlyFee.clear();
    initialPaymentAmount.clear();
    errorMessage.value = '';

    if (id == null) return;

    isLoadingCentre.value = true;
    try {
      selectedCentre.value = await _service.getCentre(id);
    } catch (_) {
      errorMessage.value = 'Could not load selected centre.';
    } finally {
      isLoadingCentre.value = false;
    }
  }

  void chooseClass(String? value) {
    selectedClass.value = value;
    selectedStream.value = null;
    selectedSubjects.clear();
    selectedBatchName.value = null;
    selectedFacultyIndex.value = null;
    monthlyFee.clear();
    selectedVoucherId.value = null;
  }

  void chooseStream(String? value) {
    selectedStream.value = value;
    selectedSubjects.clear();
    selectedBatchName.value = null;
    selectedFacultyIndex.value = null;
    monthlyFee.clear();
    selectedVoucherId.value = null;
  }

  void toggleSubject(String subject, bool selected) {
    if (selected && !selectedSubjects.contains(subject)) {
      selectedSubjects.add(subject);
    }
    if (!selected) selectedSubjects.remove(subject);

    selectedBatchName.value = null;
    selectedFacultyIndex.value = null;
    monthlyFee.clear();
    selectedVoucherId.value = null;
  }

  Map<String, dynamic>? get selectedBatch {
    final name = selectedBatchName.value;
    if (name == null) return null;
    return batches.firstWhereOrNull(
          (b) => (b['name'] ?? '').toString() == name,
    );
  }

  Map<String, dynamic>? get selectedFacultyMember {
    final i = selectedFacultyIndex.value;
    final list = faculty;
    if (i == null || i < 0 || i >= list.length) return null;
    return list[i];
  }

  void chooseBatch(String? name) {
    selectedBatchName.value = name;
    selectedVoucherId.value = null;
    final batch = selectedBatch;
    monthlyFee.text = batch?['monthlyFee']?.toString() ?? '';
    selectedFacultyIndex.value = null;
  }

  Future<String?> submitEnrollment() async {
    if (isSubmitting.value) return null;
    errorMessage.value = '';

    if (!(formKey.currentState?.validate() ?? false)) return null;
    if (selectedCentre.value == null) return _error('Select a centre.');
    if (selectedClass.value == null) return _error('Select a class.');
    if (needsStream && selectedStream.value == null) {
      return _error('Select a stream.');
    }
    if (selectedSubjects.isEmpty) {
      return _error('Select at least one subject.');
    }

    final batch = selectedBatch;
    if (batch == null) return _error('Select a matching batch.');
    if (faculty.isNotEmpty && selectedFacultyMember == null) {
      return _error('Select a faculty member.');
    }

    final originalFee = originalBatchFee;
    var discountToSave = selectedDiscount;
    var fee = finalMonthlyFee;
    if (originalFee < 0 || fee < 0) return _error('Enter a valid monthly fee.');

    // Re-check the selected voucher is still active in Firestore before saving.
    final voucherId = selectedVoucherId.value;
    Map<String, dynamic>? voucherToSave;
    if (voucherId != null) {
      voucherToSave = await _service.getActiveVoucher(voucherId);
      if (voucherToSave == null) {
        selectedVoucherId.value = null;
        _refreshFeeFromSelection();
        return _error('This discount voucher is no longer active. Please select another.');
      }
      final rawAmount = voucherToSave['amount'];
      final voucherAmount = rawAmount is num
          ? rawAmount.toDouble()
          : double.tryParse(rawAmount?.toString() ?? '') ?? 0;
      if (voucherAmount <= 0) {
        selectedVoucherId.value = null;
        _refreshFeeFromSelection();
        return _error('The selected discount voucher has an invalid amount.');
      }
      discountToSave = voucherAmount.clamp(0.0, originalFee).toDouble();
      fee = (originalFee - discountToSave).clamp(0.0, double.infinity).toDouble();
      monthlyFee.text = fee.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '');
    }

    var amountPaid = 0.0;
    if (isInitialFeePaid.value) {
      amountPaid = double.tryParse(initialPaymentAmount.text.trim()) ?? 0;
      if (amountPaid <= 0) return _error('Enter the amount received.');
    }

    isSubmitting.value = true;
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final due = _addMonthClamped(start);
      final end = due.subtract(const Duration(days: 1));
      final centre = selectedCentre.value!;
      final teacher = selectedFacultyMember;

      final period = <String, dynamic>{
        'periodStart': Timestamp.fromDate(start),
        'periodEnd': Timestamp.fromDate(end),
        'dueDate': Timestamp.fromDate(due),
        'monthlyFee': fee,
        'amountPaid': amountPaid,
        'status': isInitialFeePaid.value ? 'paid' : 'unpaid',
        'paidAt': isInitialFeePaid.value ? Timestamp.fromDate(start) : null,
      };

      return await _service.createStudent({
        'fullName': studentName.text.trim(),
        'studentPhone': studentPhone.text.trim(),
        'parentPhone': parentPhone.text.trim(),
        'address': address.text.trim(),
        'centreId': selectedCentreId.value,
        'centreName': (centre['name'] ?? '').toString(),
        'centreArea': (centre['area'] ?? '').toString(),
        'className': selectedClass.value,
        'stream': needsStream ? selectedStream.value : null,
        'subjects': selectedSubjects.toList(),
        'batchName': (batch['name'] ?? '').toString(),
        'batch': batch,
        'facultyName': (teacher?['name'] ?? '').toString(),
        'facultyImageUrl': (teacher?['imageUrl'] ?? '').toString(),
        'faculty': teacher,
        'monthlyFee': fee,
        'originalMonthlyFee': originalFee,
        'discountAmount': discountToSave,
        'discountVoucherId': voucherId,
        'discountVoucherName': (voucherToSave?['name'] ?? '').toString(),
        'enrollmentDate': Timestamp.fromDate(start),
        'feePeriods': [period],
        'currentFeeStatus': isInitialFeePaid.value ? 'paid' : 'unpaid',
        'nextFeeDueDate': Timestamp.fromDate(due),
        'isActive': true,
        'schemaVersion': 1,
      });
    } catch (_) {
      errorMessage.value =
      'Could not enroll student. Check Firestore rules and connection.';
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  String? _error(String message) {
    errorMessage.value = message;
    return null;
  }

  List<String> _stringList(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).toList();
    if (value is String && value.trim().isNotEmpty) {
      return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return <String>[];
  }

  DateTime _addMonthClamped(DateTime date) {
    final firstNext = date.month == 12
        ? DateTime(date.year + 1, 1, 1)
        : DateTime(date.year, date.month + 1, 1);
    final lastDay = DateTime(firstNext.year, firstNext.month + 1, 0).day;
    return DateTime(
      firstNext.year,
      firstNext.month,
      date.day > lastDay ? lastDay : date.day,
    );
  }

  @override
  void onClose() {
    studentName.dispose();
    studentPhone.dispose();
    parentPhone.dispose();
    address.dispose();
    monthlyFee.dispose();
    initialPaymentAmount.dispose();
    super.onClose();
  }
}

