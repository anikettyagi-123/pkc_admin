import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/active_student_controller.dart';
import 'active_student_details_view.dart';
import 'active_student_overview.dart';



class EnrolledStudentsListView extends StatelessWidget {
  EnrolledStudentsListView({super.key, this.activeOnly = false, this.unpaidOnly = false, this.batchFilter, this.centreFilter});

  final bool activeOnly;
  final bool unpaidOnly;
  final String? batchFilter;
  final String? centreFilter;

  final EnrolledStudentsController c = Get.put(EnrolledStudentsController());

  static const bg = Color(0xFFF8F5F0);
  static const ink = Color(0xFF30251E);
  static const brown = Color(0xFF704321);
  static const muted = Color(0xFF87796D);
  static const line = Color(0xFFE8DDD1);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: bg,
    appBar: AppBar(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      title: Text(
        'Enrolled Students',
        style: TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          fontSize: 19.sp,
        ),
      ),
    ),
    body: SafeArea(
      child: Obx(() {
        if (c.isLoading.value)
          return const Center(child: CircularProgressIndicator(color: brown));
        if (c.errorMessage.value.isNotEmpty)
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Text(
                c.errorMessage.value,
                textAlign: TextAlign.center,
                style: TextStyle(color: ink, fontSize: 13.sp),
              ),
            ),
          );
        final list = c.filteredStudents.where((doc) {
          final d = doc.data();
          if (activeOnly && d['isActive'] == false) return false;
          if (unpaidOnly && !EnrolledStudentsController.hasOutstandingForView(d)) return false;
          if (batchFilter != null && (d['batchName'] ?? d['batch'] ?? 'Unassigned').toString() != batchFilter) return false;
          if (centreFilter != null && (d['centreId'] ?? '').toString() != centreFilter) return false;
          return true;
        }).toList();
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 10.h),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF79502F), Color(0xFF4D3020)],
                      ),
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${c.students.length} students',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Manage enrolments and monthly fee payments',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.school_rounded,
                          size: 36.sp,
                          color: const Color(0xFFF1D3AE),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  DropdownButtonFormField<String>(
                    value:
                    c.selectedCentreId.value ??
                        EnrolledStudentsController.allCentresValue,
                    isExpanded: true,
                    decoration: _decoration(
                      'Filter by centre',
                    ).copyWith(prefixIcon: const Icon(Icons.apartment_rounded)),
                    items: [
                      const DropdownMenuItem(
                        value: EnrolledStudentsController.allCentresValue,
                        child: Text('All centres'),
                      ),
                      ...c.centres.map((doc) {
                        final d = doc.data();
                        final name = (d['name'] ?? 'Unnamed centre').toString();
                        final area = (d['area'] ?? '').toString();
                        return DropdownMenuItem(
                          value: doc.id,
                          child: Text(
                            area.isEmpty ? name : '$name • $area',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }),
                    ],
                    onChanged: c.selectCentre,
                  ),
                  SizedBox(height: 10.h),
                  TextField(
                    controller: c.searchController,
                    decoration:
                    _decoration(
                      'Search name, mobile, ID, subject or batch',
                    ).copyWith(
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: IconButton(
                        onPressed: c.searchController.clear,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Expanded(child: _statPill('Active students', '${c.activeStudentCount}', Icons.groups_rounded, onTap: () => Get.to(() => ActiveStudentsOverviewView()))),
                      SizedBox(width: 8.w),
                      Expanded(child: _statPill('Outstanding', '₹${c.totalOutstanding.toStringAsFixed(0)}', Icons.account_balance_wallet_rounded, onTap: () => Get.to(() => OutstandingOverviewView()))),
                    ],
                  ),

                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                child: Padding(
                  padding: EdgeInsets.all(28.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_search_rounded,
                        size: 48.sp,
                        color: muted,
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        'No students found',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Try another centre or search term.',
                        style: TextStyle(fontSize: 12.sp, color: muted),
                      ),
                    ],
                  ),
                ),
              )
                  : ListView.separated(
                padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 20.h),
                itemCount: list.length,
                separatorBuilder: (_, __) => SizedBox(height: 10.h),
                itemBuilder: (_, i) => _studentCard(list[i]),
              ),
            ),
          ],
        );
      }),
    ),
  );

  Future<void> _confirmDeleteStudent(
      QueryDocumentSnapshot<Map<String, dynamic>> doc,
      ) async {
    // The search field can still hold focus when the delete icon is tapped.
    // Unfocus it before opening the dialog so the keyboard does not reappear
    // when the dialog is dismissed (Cancel or Delete).
    FocusManager.instance.primaryFocus?.unfocus();

    final data = doc.data();
    final name =
    (data['fullName'] ?? data['studentName'] ?? 'this student').toString();

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete student?'),
        content: Text(
          'Are you sure you want to permanently delete $name? '
              'This will also delete the student\'s attendance records. '
              'This action cannot be undone.',
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFB42318),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    // Ensure no previously focused TextField restores the soft keyboard.
    FocusManager.instance.primaryFocus?.unfocus();

    if (confirmed == true) {
      await c.deleteStudent(doc.id);
    }
  }

  Widget _studentCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final name = (d['fullName'] ?? d['studentName'] ?? 'Student').toString();
    final id = (d['studentId'] ?? doc.id).toString();
    final phone = (d['studentPhone'] ?? d['phone'] ?? '').toString();
    final subjects = d['subjects'] is List
        ? (d['subjects'] as List).map((e) => e.toString()).join(', ')
        : (d['subjects'] ?? '').toString();
    final monthly = _number(d['monthlyFee']);
    final status = _status(d);
    final balance = _currentBalance(d);
    final paid = (monthly - balance).clamp(0, monthly).toDouble();
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(17.r),
        onTap: () =>
            Get.to(() => EnrolledStudentDetailsView(studentDocId: doc.id)),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17.r),
            border: Border.all(color: line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0E7DC),
                      borderRadius: BorderRadius.circular(13.r),
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'S',
                        style: TextStyle(
                          color: brown,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          '$id  •  $phone',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 10.5.sp),
                        ),
                      ],
                    ),
                  ),
                  _statusPill(status),
                  SizedBox(width: 4.w),
                  Obx(
                        () {
                      final isDeleting =
                      c.deletingStudentIds.contains(doc.id);
                      return IconButton(
                        tooltip: 'Delete student',
                        visualDensity: VisualDensity.compact,
                        constraints: BoxConstraints(
                          minWidth: 36.w,
                          minHeight: 36.w,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: isDeleting
                            ? null
                            : () => _confirmDeleteStudent(doc),
                        icon: isDeleting
                            ? SizedBox(
                          width: 17.w,
                          height: 17.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFB42318),
                          ),
                        )
                            : Icon(
                          Icons.delete_outline_rounded,
                          color: const Color(0xFFB42318),
                          size: 21.sp,
                        ),
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 6.h,
                children: [
                  _tag((d['className'] ?? '').toString()),
                  _tag((d['batchName'] ?? d['batch'] ?? '').toString()),
                ].where((w) => true).toList(),
              ),
              if (subjects.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Text(
                  subjects,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 11.sp),
                ),
              ],
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF7F3),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Expanded(child: _moneyColumn('Monthly fee', monthly)),
                    Expanded(child: _moneyColumn('Paid this cycle', paid)),
                    Expanded(
                      child: _moneyColumn(
                        'Total outstanding',
                        balance,
                        emphasis: true,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: muted,
                      size: 22.sp,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moneyColumn(String label, double value, {bool emphasis = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: muted, fontSize: 9.5.sp),
          ),
          SizedBox(height: 3.h),
          Text(
            '₹${value.toStringAsFixed(0)}',
            style: TextStyle(
              color: emphasis ? const Color(0xFFB54708) : ink,
              fontSize: 12.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );

  Widget _tag(String text) => Container(
    padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
    decoration: BoxDecoration(
      color: const Color(0xFFF0E7DC),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Text(
      text.isEmpty ? '—' : text,
      style: TextStyle(
        color: brown,
        fontSize: 10.sp,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _statusPill(String status) {
    final color = status == 'Paid'
        ? const Color(0xFF267647)
        : status == 'Overdue'
        ? const Color(0xFFB42318)
        : status == 'Partial'
        ? const Color(0xFF9A6700)
        : muted;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 9.5.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _statPill(String label, String value, IconData icon, {VoidCallback? onTap}) => InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(13.r), child: Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: line), borderRadius: BorderRadius.circular(13.r)),
    child: Row(children: [
      Icon(icon, color: brown, size: 18.sp),
      SizedBox(width: 7.w),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: muted, fontSize: 9.5.sp)),
        SizedBox(height: 3.h),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 13.sp)),
      ])),
    ]),
  ));

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: muted, fontSize: 12.sp),
    filled: true,
    fillColor: Colors.white,
    contentPadding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 13.h),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13.r),
      borderSide: const BorderSide(color: line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13.r),
      borderSide: const BorderSide(color: line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13.r),
      borderSide: const BorderSide(color: brown, width: 1.4),
    ),
  );

  double _number(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

  double _currentBalance(Map<String, dynamic> d) {
    final periods = d['feePeriods'];
    if (periods is List && periods.isNotEmpty) {
      // Include every unpaid period, not just the current month's balance.
      // Example: ₹1,500 carried forward + ₹2,000 current month = ₹3,500.
      return periods.whereType<Map>().fold<double>(
        0,
            (sum, item) =>
        sum +
            (_number(item['amountDue'] ?? d['monthlyFee']) -
                _number(item['amountPaid']))
                .clamp(0, double.infinity)
                .toDouble(),
      );
    }
    return _number(d['currentFeeRemaining'] ?? d['monthlyFee']);
  }

  String _status(Map<String, dynamic> d) {
    final periods = d['feePeriods'];
    if (periods is List && periods.isNotEmpty) {
      final now = DateTime.now();
      for (final item in periods) {
        if (item is Map) {
          final start = _date(item['startDate']);
          final end = _date(item['endDate']);
          if (start != null &&
              end != null &&
              !now.isBefore(start) &&
              !now.isAfter(end)) {
            final due = _number(item['amountDue'] ?? d['monthlyFee']);
            final paid = _number(item['amountPaid']);
            if (paid >= due) return 'Paid';
            if (now.isAfter(end)) return 'Overdue';
            return paid > 0 ? 'Partial' : 'Unpaid';
          }
        }
      }
    }
    final raw = (d['currentFeeStatus'] ?? 'Unpaid').toString();
    final due = _date(d['nextFeeDueDate']);
    if (raw != 'Paid' && due != null && DateTime.now().isAfter(due))
      return 'Overdue';
    return raw;
  }

  DateTime? _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}