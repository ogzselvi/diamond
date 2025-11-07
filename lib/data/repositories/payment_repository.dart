import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment_model.dart';

class PaymentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'payments';

  // Get all payments
  Stream<List<PaymentModel>> getPayments() {
    return _firestore
        .collection(_collection)
        .orderBy('dueDate', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PaymentModel.fromFirestore(doc)).toList());
  }

  // Get payments by customer
  Stream<List<PaymentModel>> getPaymentsByCustomer(String customerId) {
    return _firestore
        .collection(_collection)
        .where('customerId', isEqualTo: customerId)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PaymentModel.fromFirestore(doc)).toList());
  }

  // Get pending payments
  Stream<List<PaymentModel>> getPendingPayments() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: PaymentStatus.pending.value)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PaymentModel.fromFirestore(doc)).toList());
  }

  // Get overdue payments
  Future<List<PaymentModel>> getOverduePayments() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: PaymentStatus.pending.value)
          .where('dueDate', isLessThan: Timestamp.now())
          .get();

      return snapshot.docs
          .map((doc) => PaymentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Gecikmiş ödemeler alınamadı: $e');
    }
  }

  // Get payments by date range
  Stream<List<PaymentModel>> getPaymentsByDateRange(
      DateTime startDate, DateTime endDate) {
    return _firestore
        .collection(_collection)
        .where('paidDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('paidDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('paidDate', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PaymentModel.fromFirestore(doc)).toList());
  }

  // Add payment
  Future<String> addPayment(PaymentModel payment) async {
    try {
      DocumentReference ref = await _firestore
          .collection(_collection)
          .add(payment.toFirestore());
      return ref.id;
    } catch (e) {
      throw Exception('Ödeme eklenemedi: $e');
    }
  }

  // Update payment
  Future<void> updatePayment(PaymentModel payment) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(payment.id)
          .update(payment.toFirestore());
    } catch (e) {
      throw Exception('Ödeme güncellenemedi: $e');
    }
  }

  // Mark payment as paid
  Future<void> markAsPaid(String paymentId, PaymentMethod method) async {
    try {
      await _firestore.collection(_collection).doc(paymentId).update({
        'status': PaymentStatus.paid.value,
        'paidDate': Timestamp.now(),
        'paymentMethod': method.value,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Ödeme güncellenemedi: $e');
    }
  }

  // Delete payment
  Future<void> deletePayment(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Ödeme silinemedi: $e');
    }
  }

  // Get total revenue by date range
  Future<double> getTotalRevenue(DateTime startDate, DateTime endDate) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: PaymentStatus.paid.value)
          .where('paidDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('paidDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      double total = 0;
      for (var doc in snapshot.docs) {
        PaymentModel payment = PaymentModel.fromFirestore(doc);
        total += payment.amount;
      }
      return total;
    } catch (e) {
      throw Exception('Toplam gelir hesaplanamadı: $e');
    }
  }

  // Get pending amount by customer
  Future<double> getPendingAmountByCustomer(String customerId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('customerId', isEqualTo: customerId)
          .where('status', isEqualTo: PaymentStatus.pending.value)
          .get();

      double total = 0;
      for (var doc in snapshot.docs) {
        PaymentModel payment = PaymentModel.fromFirestore(doc);
        total += payment.amount;
      }
      return total;
    } catch (e) {
      throw Exception('Bekleyen ödeme tutarı hesaplanamadı: $e');
    }
  }
}
