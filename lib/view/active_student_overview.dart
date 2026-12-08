import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/active_student_controller.dart';
import 'active_student_list.dart';

class ActiveStudentsOverviewView extends StatelessWidget {
  ActiveStudentsOverviewView({super.key});

  final EnrolledStudentsController c = Get.find<EnrolledStudentsController>();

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
        'Active Students',
        style: TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          fontSize: 19.sp,
        ),
      ),
    ),
    body: Obx(() {
      final active = c.students
          .where((d) => d.data()['isActive'] != false)
          .toList();
      final groups = _groups(active, c);
      return ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _summary(
            'Total active students',
            '${active.length}',
            Icons.groups_rounded,
          ),
          SizedBox(height: 14.h),
          Text(
            'Student strength by batch and centre',
            style: TextStyle(
              color: ink,
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 9.h),
          if (groups.isEmpty)
            _empty('No active students found.')
          else
            ...groups.map(
              (g) => _groupCard(
                batch: g.batch,
                centre: g.centre,
                count: g.docs.length,
                onTap: () {
                  c.selectedCentreId.value = null;
                  Get.to(
                    () => EnrolledStudentsListView(
                      activeOnly: true,
                      batchFilter: g.batchKey,
                      centreFilter: g.centreId,
                    ),
                  );
                },
              ),
            ),
        ],
      );
    }),
  );

  static Widget _summary(String label, String value, IconData icon) =>
      Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF79502F), Color(0xFF4D3020)],
          ),
          borderRadius: BorderRadius.circular(17.r),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFF1D3AE), size: 31.sp),
            SizedBox(width: 12.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.white70, fontSize: 11.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  static Widget _groupCard({
    required String batch,
    required String centre,
    required int count,
    required VoidCallback onTap,
  }) => Card(
    elevation: 0,
    color: Colors.white,
    margin: EdgeInsets.only(bottom: 9.h),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15.r),
      side: const BorderSide(color: line),
    ),
    child: ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
      leading: Container(
        width: 43.w,
        height: 43.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF0E7DC),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(Icons.groups_rounded, color: brown, size: 22.sp),
      ),
      title: Text(
        batch,
        style: TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          fontSize: 13.sp,
        ),
      ),
      subtitle: Padding(
        padding: EdgeInsets.only(top: 4.h),
        child: Row(
          children: [
            Icon(Icons.apartment_rounded, size: 13.sp, color: muted),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                centre,
                style: TextStyle(color: muted, fontSize: 11.sp),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: brown,
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            'students',
            style: TextStyle(color: muted, fontSize: 9.sp),
          ),
        ],
      ),
    ),
  );

  static Widget _empty(String text) => Padding(
    padding: EdgeInsets.all(28.w),
    child: Center(
      child: Text(
        text,
        style: TextStyle(color: muted, fontSize: 13.sp),
      ),
    ),
  );
}

class OutstandingOverviewView extends StatelessWidget {
  OutstandingOverviewView({super.key});

  final EnrolledStudentsController c = Get.find<EnrolledStudentsController>();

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
        'Outstanding Fees',
        style: TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          fontSize: 19.sp,
        ),
      ),
    ),
    body: Obx(() {
      final query = c.searchQuery.value;
      final unpaid = c.students.where((doc) {
        final d = doc.data();
        if (!EnrolledStudentsController.hasOutstandingForView(d)) return false;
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
        ].map((e) => (e ?? '').toString().toLowerCase()).join(' ');
        return searchable.contains(query);
      }).toList();
      final groups = _groups(unpaid, c, outstanding: true);
      final total = unpaid.fold<double>(
        0,
        (sum, d) =>
            sum + EnrolledStudentsController.outstandingForView(d.data()),
      );
      return ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9C3D2E), Color(0xFF6E271E)],
              ),
              borderRadius: BorderRadius.circular(17.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Colors.white70,
                  size: 30.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total outstanding',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11.sp,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '₹${total.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${unpaid.length} students',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          TextField(
            controller: c.searchController,
            decoration: InputDecoration(
              hintText: 'Search student name, mobile or ID',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                onPressed: c.searchController.clear,
                icon: const Icon(Icons.close_rounded),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 13.w,
                vertical: 13.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13.r),
                borderSide: const BorderSide(color: line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13.r),
                borderSide: const BorderSide(color: line),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Unpaid balance by batch and centre',
            style: TextStyle(
              color: ink,
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 9.h),
          if (groups.isEmpty)
            Padding(
              padding: EdgeInsets.all(28.w),
              child: Center(
                child: Text(
                  'No outstanding balances found.',
                  style: TextStyle(color: muted, fontSize: 13.sp),
                ),
              ),
            )
          else
            ...groups.map(
              (g) => Card(
                elevation: 0,
                color: Colors.white,
                margin: EdgeInsets.only(bottom: 9.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                  side: const BorderSide(color: line),
                ),
                child: ListTile(
                  onTap: () {
                    c.selectedCentreId.value = null;
                    Get.to(
                      () => EnrolledStudentsListView(
                        unpaidOnly: true,
                        batchFilter: g.batchKey,
                        centreFilter: g.centreId,
                      ),
                    );
                  },
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 5.h,
                  ),
                  leading: Container(
                    width: 43.w,
                    height: 43.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBE9E7),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.receipt_long_rounded,
                      color: const Color(0xFF9C3D2E),
                      size: 22.sp,
                    ),
                  ),
                  title: Text(
                    g.batch,
                    style: TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.sp,
                    ),
                  ),
                  subtitle: Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Row(
                      children: [
                        Icon(
                          Icons.apartment_rounded,
                          size: 13.sp,
                          color: muted,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            '${g.centre} • ${g.docs.length} students',
                            style: TextStyle(color: muted, fontSize: 10.5.sp),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${g.balance.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: const Color(0xFFB42318),
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'due',
                        style: TextStyle(color: muted, fontSize: 9.sp),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    }),
  );
}

class _BatchGroup {
  _BatchGroup({
    required this.batch,
    required this.batchKey,
    required this.centre,
    required this.centreId,
  });

  final String batch;
  final String batchKey;
  final String centre;
  final String? centreId;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs = [];
  double balance = 0;
}

List<_BatchGroup> _groups(
  List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  EnrolledStudentsController c, {
  bool outstanding = false,
}) {
  final centreNames = <String, String>{
    for (final doc in c.centres)
      doc.id: (doc.data()['name'] ?? 'Unnamed centre').toString(),
  };
  final map = <String, _BatchGroup>{};
  for (final doc in docs) {
    final d = doc.data();
    final batchKey = (d['batchName'] ?? d['batch'] ?? 'Unassigned').toString();
    final centreId = (d['centreId'] ?? '').toString();
    final key = '$centreId::$batchKey';
    final group = map.putIfAbsent(
      key,
      () => _BatchGroup(
        batch: batchKey,
        batchKey: batchKey,
        centre:
            centreNames[centreId] ??
            (centreId.isEmpty ? 'Centre not assigned' : 'Centre'),
        centreId: centreId,
      ),
    );
    group.docs.add(doc);
    if (outstanding) {
      group.balance += EnrolledStudentsController.outstandingForView(d);
    }
  }
  final result = map.values.toList();
  result.sort((a, b) {
    final centre = a.centre.toLowerCase().compareTo(b.centre.toLowerCase());
    return centre != 0
        ? centre
        : a.batch.toLowerCase().compareTo(b.batch.toLowerCase());
  });
  return result;
}
