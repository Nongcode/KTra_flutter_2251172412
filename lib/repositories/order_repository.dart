import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderRepository {
  final _db = FirebaseFirestore.instance;

  // 1. Đặt Hàng (Create Order)
  Future<void> createOrder(OrderModel order) async {
    return _db.runTransaction((transaction) async {
      double calculatedSubtotal = 0;
      
      for (var item in order.items) {
        final productId = item['productId'];
        final quantity = item['quantity'] as int;
        
        final productRef = _db.collection('products').doc(productId);
        final productSnapshot = await transaction.get(productRef);

        if (!productSnapshot.exists) {
          throw Exception("Sản phẩm ID $productId không tồn tại!");
        }

        // Ép kiểu dữ liệu tại đây
        final data = productSnapshot.data() as Map<String, dynamic>;
        final currentStock = data['stock'] as int;
        final price = (data['price'] is int) ? (data['price'] as int).toDouble() : (data['price'] as double);

        if (currentStock < quantity) {
          throw Exception("Sản phẩm '${data['name']}' không đủ hàng (Còn: $currentStock, Mua: $quantity)");
        }

        calculatedSubtotal += price * quantity;

        transaction.update(productRef, {'stock': currentStock - quantity});
      }

      final newOrderRef = _db.collection('orders').doc();
      final newOrderData = order.toMap();
      newOrderData['subtotal'] = calculatedSubtotal;
      newOrderData['total'] = calculatedSubtotal + order.shippingFee;
      newOrderData['orderDate'] = Timestamp.now();
      newOrderData['status'] = 'pending';

      transaction.set(newOrderRef, newOrderData);
    });
  }

  // 2. Cập nhật Trạng thái Đơn hàng
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    return _db.runTransaction((transaction) async {
      final orderRef = _db.collection('orders').doc(orderId);
      final orderSnapshot = await transaction.get(orderRef);

      if (!orderSnapshot.exists) throw Exception("Đơn hàng không tồn tại");

      // Ép kiểu dữ liệu tại đây
      final orderData = orderSnapshot.data() as Map<String, dynamic>;
      final oldStatus = orderData['status'] as String;
      
      if (newStatus == 'cancelled' && oldStatus != 'cancelled') {
        final items = List<Map<String, dynamic>>.from(orderData['items']);
        
        for (var item in items) {
          final productId = item['productId'];
          final quantity = item['quantity'] as int;
          
          final productRef = _db.collection('products').doc(productId);
          final productSnap = await transaction.get(productRef);
          
          if (productSnap.exists) {
            final productData = productSnap.data() as Map<String, dynamic>; // Ép kiểu
            final currentStock = productData['stock'] as int;
            transaction.update(productRef, {'stock': currentStock + quantity});
          }
        }
      }

      transaction.update(orderRef, {'status': newStatus});
    });
  }

  // 3. Lấy đơn hàng của Customer
  Stream<List<OrderModel>> getOrdersByCustomer(String customerId) {
    return _db
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)) // <--- SỬA Ở ĐÂY
            .toList());
  }

  // 4. Lấy đơn hàng theo Trạng thái
  Stream<List<OrderModel>> getOrdersByStatus(String status) {
     Query query = _db.collection('orders');
     if (status != 'All') {
       query = query.where('status', isEqualTo: status);
     }
     return query
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)) // <--- SỬA Ở ĐÂY
            .toList());
  }

  // 5. Lấy đơn hàng theo ID
  Future<OrderModel?> getOrderById(String orderId) async {
    final doc = await _db.collection('orders').doc(orderId).get();
    if (doc.exists && doc.data() != null) {
      return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id); // <--- SỬA Ở ĐÂY
    }
    return null;
  }
}