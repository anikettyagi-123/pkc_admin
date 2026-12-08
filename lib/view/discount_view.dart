import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/discout_cotroller.dart';


class FeeDiscountVoucherView extends StatelessWidget {
  FeeDiscountVoucherView({super.key});

  static const _bg = Color(0xFFF8F5F0);
  static const _ink = Color(0xFF30251E);
  static const _brown = Color(0xFF704321);
  static const _muted = Color(0xFF87796D);
  static const _border = Color(0xFFE9DED2);
  static const _green = Color(0xFF397653);
  static const _red = Color(0xFFB34A3C);

  final FeeDiscountVoucherController controller =
      Get.isRegistered<FeeDiscountVoucherController>()
      ? Get.find<FeeDiscountVoucherController>()
      : Get.put(FeeDiscountVoucherController());

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        onPressed: Get.back,
        icon: const Icon(Icons.arrow_back_rounded, color: _ink),
      ),
      title: Text(
        'Fee Discount Vouchers',
        style: TextStyle(
          color: _ink,
          fontSize: 18.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    body: SafeArea(
      child: Obx(() {
        final items = controller.filteredVouchers;
        return ListView(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 28.h),
          children: [
            _summaryCard(),
            SizedBox(height: 18.h),
            SizedBox(
              height: 52.h,
              child: ElevatedButton.icon(
                onPressed: _showCreateVoucherSheet,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create discount voucher'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _brown,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  textStyle: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SizedBox(height: 22.h),
            Text(
              'Your vouchers',
              style: TextStyle(
                color: _ink,
                fontSize: 19.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              children: [
                _filterChip('Active', 'active'),
                _filterChip('Inactive', 'inactive'),
                _filterChip('All', 'all'),
              ],
            ),
            SizedBox(height: 14.h),
            if (controller.isLoading.value)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              _emptyState()
            else
              ...items.map(_voucherCard),
          ],
        );
      }),
    ),
  );

  Widget _summaryCard() => Container(
    padding: EdgeInsets.all(18.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22.r),
      border: Border.all(color: _border),
    ),
    child: Row(
      children: [
        Expanded(
          child: _summaryItem(
            'Active',
            controller.activeCount,
            _green,
            Icons.check_circle_outline_rounded,
          ),
        ),
        Container(width: 1, height: 48.h, color: _border),
        Expanded(
          child: _summaryItem(
            'Inactive',
            controller.inactiveCount,
            _muted,
            Icons.pause_circle_outline_rounded,
          ),
        ),
      ],
    ),
  );

  Widget _summaryItem(String label, int count, Color color, IconData icon) =>
      Column(
        children: [
          Icon(icon, color: color, size: 23.sp),
          SizedBox(height: 7.h),
          Text(
            '$count',
            style: TextStyle(
              color: _ink,
              fontSize: 23.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            label,
            style: TextStyle(color: _muted, fontSize: 11.sp),
          ),
        ],
      );

  Widget _filterChip(String label, String value) {
    final selected = controller.statusFilter.value == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => controller.statusFilter.value = value,
      selectedColor: const Color(0xFFEADAC8),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? _brown : _muted,
        fontSize: 12.sp,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(color: selected ? _brown : _border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      showCheckmark: false,
    );
  }

  Widget _voucherCard(Map<String, dynamic> voucher) {
    final active = voucher['status'] == 'active';
    final name = (voucher['name'] ?? 'Unnamed voucher').toString();
    final rawAmount = voucher['amount'];
    final amount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse('$rawAmount') ?? 0;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8DC),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Icons.confirmation_number_outlined,
                  color: _brown,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _ink,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      '₹${_formatAmount(amount)} discount',
                      style: TextStyle(
                        color: _brown,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFE6F3E9)
                      : const Color(0xFFF0ECE8),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  active ? 'ACTIVE' : 'INACTIVE',
                  style: TextStyle(
                    color: active ? _green : _muted,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 15.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.toggleStatus(voucher),
                  icon: Icon(
                    active
                        ? Icons.pause_circle_outline_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 18.sp,
                  ),
                  label: Text(active ? 'Deactivate' : 'Activate'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: active ? _brown : _green,
                    side: BorderSide(
                      color: active ? _border : _green.withValues(alpha: 0.4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    textStyle: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              IconButton(
                tooltip: 'Delete voucher',
                onPressed: () => _confirmDelete(voucher),
                style: IconButton.styleFrom(
                  foregroundColor: _red,
                  backgroundColor: const Color(0xFFFFF0ED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyState() => Container(
    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 34.h),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20.r),
      border: Border.all(color: _border),
    ),
    child: Column(
      children: [
        Icon(
          Icons.confirmation_number_outlined,
          size: 42.sp,
          color: const Color(0xFFB7A392),
        ),
        SizedBox(height: 12.h),
        Text(
          'No ${controller.statusFilter.value == 'all' ? '' : '${controller.statusFilter.value} '}vouchers yet',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _ink,
            fontSize: 15.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          'Create a voucher to make it available for fee discounts.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _muted, fontSize: 12.sp, height: 1.4),
        ),
      ],
    ),
  );

  void _showCreateVoucherSheet() {
    controller.nameController.clear();
    controller.amountController.clear();
    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 22.h),
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: _border,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'Create discount voucher',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Add a voucher name and fixed discount amount.',
                  style: TextStyle(color: _muted, fontSize: 12.sp),
                ),
                SizedBox(height: 22.h),
                _fieldLabel('Voucher name / coupon code'),
                SizedBox(height: 8.h),
                TextField(
                  controller: controller.nameController,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    'e.g. DIWALI500',
                    Icons.confirmation_number_outlined,
                  ),
                ),
                SizedBox(height: 16.h),
                _fieldLabel('Discount amount (₹)'),
                SizedBox(height: 8.h),
                TextField(
                  controller: controller.amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  decoration: _inputDecoration(
                    'e.g. 500',
                    Icons.currency_rupee_rounded,
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F3E9),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: _green,
                        size: 18.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'New vouchers are saved as Active by default.',
                          style: TextStyle(
                            color: _green,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: ElevatedButton(
                      onPressed: controller.isSaving.value
                          ? null
                          : () => controller.createVoucher(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brown,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: _brown.withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                      ),
                      child: controller.isSaving.value
                          ? SizedBox(
                              width: 21.w,
                              height: 21.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Save voucher',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _confirmDelete(Map<String, dynamic> voucher) {
    final name = (voucher['name'] ?? 'this voucher').toString();
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          'Delete voucher?',
          style: TextStyle(
            color: _ink,
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          '“$name” will be permanently removed from Firebase. This cannot be undone.',
          style: TextStyle(color: _muted, fontSize: 13.sp, height: 1.45),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteVoucher(voucher);
            },
            child: const Text('Delete', style: TextStyle(color: _red)),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) => Text(
    text,
    style: TextStyle(color: _ink, fontSize: 12.sp, fontWeight: FontWeight.w700),
  );

  InputDecoration _inputDecoration(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: const Color(0xFFB0A397), fontSize: 13.sp),
        prefixIcon: Icon(icon, color: _brown, size: 20.sp),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 15.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: _brown, width: 1.4),
        ),
      );

  String _formatAmount(double amount) => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
}
