import 'package:cloud_firestore/cloud_firestore.dart';

class FeeDiscountVoucherFirebase {
  FeeDiscountVoucherFirebase({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  static const String collectionName = 'fee_discount_vouchers';

  CollectionReference<Map<String, dynamic>> get _vouchers =>
      _firestore.collection(collectionName);

  Stream<List<Map<String, dynamic>>> watchVouchers() {
    return _vouchers.orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => <String, dynamic>{
        ...doc.data(),
        'id': doc.id,
      }).toList(),
    );
  }

  Future<void> createVoucher({required String name, required double amount}) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('Please enter a voucher name.');
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError('Discount amount must be greater than zero.');
    }
    await _vouchers.add({
      'name': cleanName,
      'amount': amount,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setVoucherStatus({required String voucherId, required bool isActive}) {
    return _vouchers.doc(voucherId).update({
      'status': isActive ? 'active' : 'inactive',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteVoucher(String voucherId) => _vouchers.doc(voucherId).delete();
}
