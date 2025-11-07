import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'customers';

  // Get all customers
  Stream<List<CustomerModel>> getCustomers() {
    return _firestore
        .collection(_collection)
        .orderBy('registrationDate', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CustomerModel.fromFirestore(doc)).toList());
  }

  // Get customer by ID
  Future<CustomerModel?> getCustomerById(String id) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return CustomerModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Müşteri bilgisi alınamadı: $e');
    }
  }

  // Search customers
  Stream<List<CustomerModel>> searchCustomers(String query) {
    return _firestore
        .collection(_collection)
        .where('firstName', isGreaterThanOrEqualTo: query)
        .where('firstName', isLessThanOrEqualTo: query + '\uf8ff')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CustomerModel.fromFirestore(doc)).toList());
  }

  // Get active customers
  Stream<List<CustomerModel>> getActiveCustomers() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: CustomerStatus.active.value)
        .orderBy('registrationDate', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CustomerModel.fromFirestore(doc)).toList());
  }

  // Add customer
  Future<String> addCustomer(CustomerModel customer) async {
    try {
      DocumentReference ref = await _firestore
          .collection(_collection)
          .add(customer.toFirestore());
      return ref.id;
    } catch (e) {
      throw Exception('Müşteri eklenemedi: $e');
    }
  }

  // Update customer
  Future<void> updateCustomer(CustomerModel customer) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(customer.id)
          .update(customer.toFirestore());
    } catch (e) {
      throw Exception('Müşteri güncellenemedi: $e');
    }
  }

  // Delete customer
  Future<void> deleteCustomer(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Müşteri silinemedi: $e');
    }
  }

  // Get customer count
  Future<int> getCustomerCount() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection(_collection).get();
      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Müşteri sayısı alınamadı: $e');
    }
  }

  // Get active customer count
  Future<int> getActiveCustomerCount() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: CustomerStatus.active.value)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Aktif müşteri sayısı alınamadı: $e');
    }
  }
}
