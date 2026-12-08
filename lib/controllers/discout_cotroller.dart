import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../firebase/doscount_firenase.dart';
import '../view/discount_view.dart';


class FeeDiscountVoucherController extends GetxController {
  FeeDiscountVoucherController({FeeDiscountVoucherFirebase? firebaseService})
      : _firebaseService = firebaseService ?? FeeDiscountVoucherFirebase();

  final FeeDiscountVoucherFirebase _firebaseService;
  final nameController = TextEditingController();
  final amountController = TextEditingController();
  final vouchers = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final isSaving = false.obs;
  final statusFilter = 'active'.obs;
  StreamSubscription<List<Map<String, dynamic>>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _firebaseService.watchVouchers().listen(
          (items) {
        vouchers.assignAll(items);
        isLoading.value = false;
      },
      onError: (_) {
        isLoading.value = false;
        _message('Unable to load vouchers', 'Check your connection and Firebase permissions.');
      },
    );
  }

  List<Map<String, dynamic>> get filteredVouchers {
    final filter = statusFilter.value;
    if (filter == 'all') return vouchers.toList();
    return vouchers.where((v) => (v['status'] ?? 'active') == filter).toList();
  }

  int get activeCount => vouchers.where((v) => v['status'] == 'active').length;
  int get inactiveCount => vouchers.where((v) => v['status'] == 'inactive').length;

  Future<bool> createVoucher() async {
    final name = nameController.text.trim();
    final amount = double.tryParse(amountController.text.trim());
    if (name.isEmpty) {
      _message('Voucher name required', 'Enter a voucher name or coupon code.');
      return false;
    }
    if (amount == null || !amount.isFinite || amount <= 0) {
      _message('Invalid amount', 'Enter a discount amount greater than ₹0.');
      return false;
    }

    isSaving.value = true;
    try {
      await _firebaseService.createVoucher(name: name, amount: amount);
      nameController.clear();
      amountController.clear();
      Get.back();
      _message('Voucher created', 'The voucher is now active.');
      return true;
    } catch (error) {
      _message('Could not create voucher', error.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> toggleStatus(Map<String, dynamic> voucher) async {
    final id = voucher['id']?.toString();
    if (id == null || id.isEmpty) return;
    final wasActive = voucher['status'] == 'active';
    try {
      await _firebaseService.setVoucherStatus(voucherId: id, isActive: !wasActive);
      _message(wasActive ? 'Voucher deactivated' : 'Voucher activated',
          wasActive ? 'It will no longer be available for new fee payments.' : 'It is active again.');
    } catch (error) {
      _message('Status update failed', error.toString());
    }
  }

  Future<void> deleteVoucher(Map<String, dynamic> voucher) async {
    final id = voucher['id']?.toString();
    if (id == null || id.isEmpty) return;
    try {
      await _firebaseService.deleteVoucher(id);
      _message('Voucher deleted', 'The voucher was removed from Firebase.');
    } catch (error) {
      _message('Delete failed', error.toString());
    }
  }

  void _message(String title, String message) => Get.snackbar(
    title, message,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(12),
  );

  @override
  void onClose() {
    _subscription?.cancel();
    nameController.dispose();
    amountController.dispose();
    super.onClose();
  }
}
