import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductRepository {
  final _db = FirebaseFirestore.instance;

  // 1. Thêm Product (3 điểm)
  Future<void> addProduct(ProductModel product) async {
    // Nếu chưa có ID thì để Firestore tự tạo (add), nếu có rồi thì set
    if (product.id.isEmpty) {
      await _db.collection('products').add(product.toMap());
    } else {
      await _db.collection('products').doc(product.id).set(product.toMap());
    }
  }

  // 2. Lấy Product theo ID (2 điểm)
  Future<ProductModel?> getProduct(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (doc.exists) {
      return ProductModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // 3. Lấy tất cả Products (2 điểm) - Dùng Stream cho Realtime
  Stream<List<ProductModel>> getAllProducts() {
    return _db.collection('products').orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // 4. Tìm kiếm Products (4 điểm) - Tìm trong name, description, brand
  Future<List<ProductModel>> searchProducts(String query) async {
    final queryLower = query.toLowerCase();
    
    // Lấy tất cả về rồi lọc (Cách này đảm bảo tìm được trên mọi trường như đề yêu cầu)
    final snapshot = await _db.collection('products').get();
    
    return snapshot.docs.map((doc) {
      return ProductModel.fromMap(doc.data(), doc.id);
    }).where((product) {
      return product.name.toLowerCase().contains(queryLower) ||
             product.description.toLowerCase().contains(queryLower) ||
             product.brand.toLowerCase().contains(queryLower);
    }).toList();
  }

  // 5. Lọc Products theo Category (2 điểm)
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    if (category == "All") return getAllProducts();
    
    return _db.collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // 6. Cập nhật Product (1 điểm)
  Future<void> updateProduct(ProductModel product) async {
    await _db.collection('products').doc(product.id).update(product.toMap());
  }
}