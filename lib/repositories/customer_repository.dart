import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final _db = FirebaseFirestore.instance;

  // 1. Thêm Customer (3 điểm)
  Future<void> addCustomer(CustomerModel customer) async {
    await _db.collection('customers').doc(customer.id).set(customer.toMap());
  }

  // 2. Lấy Customer theo ID (2 điểm)
  Future<CustomerModel?> getCustomer(String id) async {
    final doc = await _db.collection('customers').doc(id).get();
    if (doc.exists) {
      return CustomerModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // 3. Lấy tất cả Customers (2 điểm)
  Stream<List<CustomerModel>> getAllCustomers() {
    return _db.collection('customers').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CustomerModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // 4. Cập nhật Customer (3 điểm)
  Future<void> updateCustomer(CustomerModel customer) async {
    await _db.collection('customers').doc(customer.id).update(customer.toMap());
  }

  // 5. Xóa Customer (2 điểm) - Có kiểm tra ràng buộc
  Future<void> deleteCustomer(String customerId) async {
    // Kiểm tra xem khách hàng có đơn hàng nào đang xử lý không
    final activeOrders = await _db
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .where('status', whereIn: ['pending', 'confirmed', 'processing', 'shipped'])
        .get();

    if (activeOrders.docs.isNotEmpty) {
      throw Exception("Không thể xóa: Khách hàng đang có đơn hàng chưa hoàn tất!");
    }

    await _db.collection('customers').doc(customerId).delete();
  }
}