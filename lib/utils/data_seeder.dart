import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';

class DataSeeder {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedData() async {
    final batch = _db.batch();

    // 1. TẠO 5 CUSTOMERS MẪU
    final customers = [
      CustomerModel(id: 'cus1', email: 'an@gmail.com', fullName: 'Nguyen Van An', phoneNumber: '0901234567', address: '123 Le Loi', city: 'HCM', postalCode: '70000', createdAt: DateTime.now(), isActive: true),
      CustomerModel(id: 'cus2', email: 'binh@gmail.com', fullName: 'Tran Thi Binh', phoneNumber: '0902345678', address: '456 Nguyen Hue', city: 'HCM', postalCode: '70000', createdAt: DateTime.now(), isActive: true),
      CustomerModel(id: 'cus3', email: 'cuong@gmail.com', fullName: 'Le Van Cuong', phoneNumber: '0903456789', address: '789 Tran Hung Dao', city: 'Hanoi', postalCode: '10000', createdAt: DateTime.now(), isActive: true),
      CustomerModel(id: 'cus4', email: 'dung@gmail.com', fullName: 'Pham Tuan Dung', phoneNumber: '0904567890', address: '321 Ba Trieu', city: 'Hanoi', postalCode: '10000', createdAt: DateTime.now(), isActive: true),
      CustomerModel(id: 'cus5', email: 'em@gmail.com', fullName: 'Hoang Thi Em', phoneNumber: '0905678901', address: '654 Dragon Bridge', city: 'Danang', postalCode: '55000', createdAt: DateTime.now(), isActive: true),
    ];

    for (var c in customers) {
      batch.set(_db.collection('customers').doc(c.id), c.toMap());
    }

    // 2. TẠO 15 PRODUCTS MẪU (Link ảnh đẹp)
    final products = [
      // Electronics
      ProductModel(id: 'p1', name: 'iPhone 15 Pro Max', description: 'Titanium design, A17 Pro chip.', price: 1200, category: 'Electronics', brand: 'Apple', stock: 10, imageUrl: 'https://cdn.tgdd.vn/Products/Images/42/305658/iphone-15-pro-max-blue-titan-1-1.jpg', rating: 4.8, reviewCount: 100, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p2', name: 'Samsung Galaxy S24 Ultra', description: 'Galaxy AI is here.', price: 1100, category: 'Electronics', brand: 'Samsung', stock: 5, imageUrl: 'https://cdn.tgdd.vn/Products/Images/42/307174/samsung-galaxy-s24-ultra-grey-1.jpg', rating: 4.7, reviewCount: 80, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p3', name: 'Sony WH-1000XM5', description: 'Best noise cancelling headphones.', price: 350, category: 'Electronics', brand: 'Sony', stock: 20, imageUrl: 'https://cdn.tgdd.vn/Products/Images/54/286588/tai-nghe-chup-tai-bluetooth-sony-wh-1000xm5-bac-1.jpg', rating: 4.5, reviewCount: 50, isAvailable: true, createdAt: DateTime.now()),
      // Clothing
      ProductModel(id: 'p4', name: 'Áo Polo Nam Coolmate', description: 'Thoáng mát, khử mùi.', price: 15, category: 'Clothing', brand: 'Coolmate', stock: 50, imageUrl: 'https://m.media-amazon.com/images/I/71-3HjGNDUL._AC_SX679_.jpg', rating: 4.2, reviewCount: 200, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p5', name: 'Quần Jeans Levi\'s 501', description: 'Original Fit Jeans.', price: 60, category: 'Clothing', brand: 'Levi\'s', stock: 30, imageUrl: 'https://m.media-amazon.com/images/I/616x+AgXbsL._AC_SX679_.jpg', rating: 4.6, reviewCount: 120, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p6', name: 'Giày Nike Air Force 1', description: 'Classic style.', price: 100, category: 'Clothing', brand: 'Nike', stock: 0, imageUrl: 'https://static.nike.com/a/images/t_PDP_1728_v1/f_auto,q_auto:eco/b7d9211c-26e7-431a-ac24-b0540fb3c00f/air-force-1-07-shoes-WrLlWX.png', rating: 4.9, reviewCount: 300, isAvailable: true, createdAt: DateTime.now()), // Hết hàng
      // Books
      ProductModel(id: 'p7', name: 'Nhà Giả Kim (The Alchemist)', description: 'Hành trình theo đuổi ước mơ.', price: 10, category: 'Books', brand: 'NXB Văn Học', stock: 100, imageUrl: 'https://m.media-amazon.com/images/I/71aFt4+OTOL._AC_UF1000,1000_QL80_.jpg', rating: 4.8, reviewCount: 10, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p8', name: 'Flutter Apprentice', description: 'Learn Flutter step by step.', price: 45, category: 'Books', brand: 'Kodeco', stock: 80, imageUrl: 'https://m.media-amazon.com/images/I/61G9m1b96nL._SY522_.jpg', rating: 4.5, reviewCount: 15, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p9', name: 'Dế Mèn Phiêu Lưu Ký', description: 'Tác phẩm văn học kinh điển.', price: 5, category: 'Books', brand: 'NXB Kim Đồng', stock: 40, imageUrl: 'https://upload.wikimedia.org/wikipedia/vi/8/8c/D%E1%BA%BF_M%C3%A8n_phi%C3%AAu_l%C6%B0u_k%C3%BD_%28b%C3%ACa_s%C3%A1ch_NXB_Kim_%C4%90%E1%BB%93ng%29.jpg', rating: 4.3, reviewCount: 30, isAvailable: true, createdAt: DateTime.now()),
      // Food
      ProductModel(id: 'p10', name: 'Combo 3 Thanh Chocolate Marou', description: 'Sô-cô-la đen Việt Nam.', price: 20, category: 'Food', brand: 'Marou', stock: 200, imageUrl: 'https://product.hstatic.net/1000104153/product/single_origin_mix_3_1c2d210106394290b850702905879288_master.jpg', rating: 4.9, reviewCount: 500, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p11', name: 'Cà phê Trung Nguyên G7', description: 'Cà phê hòa tan 3in1.', price: 8, category: 'Food', brand: 'Trung Nguyên', stock: 60, imageUrl: 'https://m.media-amazon.com/images/I/71wL5+8tUUL._AC_SX679_.jpg', rating: 4.7, reviewCount: 250, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p12', name: 'Trà Xanh Matcha Nhật Bản', description: 'Bột matcha nguyên chất.', price: 15, category: 'Food', brand: 'Itoen', stock: 90, imageUrl: 'https://m.media-amazon.com/images/I/71pL1Vj+N+L._AC_SX679_.jpg', rating: 4.4, reviewCount: 100, isAvailable: true, createdAt: DateTime.now()),
      // Toys
      ProductModel(id: 'p13', name: 'LEGO Star Wars Millennium Falcon', description: 'Bộ lắp ráp phi thuyền.', price: 160, category: 'Toys', brand: 'Lego', stock: 15, imageUrl: 'https://m.media-amazon.com/images/I/81+GIkwqLcL._AC_SX679_.jpg', rating: 4.8, reviewCount: 1000, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p14', name: 'Gấu Bông Teddy Cao Cấp', description: 'Mềm mại, size lớn 1m2.', price: 30, category: 'Toys', brand: 'Teddy House', stock: 40, imageUrl: 'https://m.media-amazon.com/images/I/71sYxH15UFL._AC_SX679_.jpg', rating: 4.5, reviewCount: 80, isAvailable: true, createdAt: DateTime.now()),
      ProductModel(id: 'p15', name: 'Xe Điều Khiển Từ Xa Off-road', description: 'Tốc độ cao, chống nước.', price: 50, category: 'Toys', brand: 'Racing Pro', stock: 5, imageUrl: 'https://m.media-amazon.com/images/I/71q+JgLgVdL._AC_SX679_.jpg', rating: 4.6, reviewCount: 60, isAvailable: true, createdAt: DateTime.now()),
    ];

    for (var p in products) {
      batch.set(_db.collection('products').doc(p.id), p.toMap());
    }

    // 3. TẠO 8 ORDERS MẪU (Nhiều trạng thái)
    final orders = [
      OrderModel(id: 'ord1', customerId: 'cus1', items: [{'productId': 'p1', 'quantity': 1, 'price': 999}], subtotal: 999, shippingFee: 30, total: 1029, orderDate: DateTime.now(), shippingAddress: 'HCM', status: 'pending', paymentMethod: 'cash', paymentStatus: 'pending'),
      OrderModel(id: 'ord2', customerId: 'cus1', items: [{'productId': 'p4', 'quantity': 2, 'price': 20}], subtotal: 40, shippingFee: 30, total: 70, orderDate: DateTime.now().subtract(const Duration(days: 1)), shippingAddress: 'HCM', status: 'confirmed', paymentMethod: 'card', paymentStatus: 'paid'),
      OrderModel(id: 'ord3', customerId: 'cus2', items: [{'productId': 'p7', 'quantity': 1, 'price': 30}], subtotal: 30, shippingFee: 30, total: 60, orderDate: DateTime.now().subtract(const Duration(days: 2)), shippingAddress: 'HCM', status: 'processing', paymentMethod: 'cash', paymentStatus: 'pending'),
      OrderModel(id: 'ord4', customerId: 'cus3', items: [{'productId': 'p2', 'quantity': 1, 'price': 1200}], subtotal: 1200, shippingFee: 30, total: 1230, orderDate: DateTime.now().subtract(const Duration(days: 3)), shippingAddress: 'Hanoi', status: 'shipped', paymentMethod: 'bank_transfer', paymentStatus: 'paid'),
      OrderModel(id: 'ord5', customerId: 'cus4', items: [{'productId': 'p10', 'quantity': 5, 'price': 5}], subtotal: 25, shippingFee: 30, total: 55, orderDate: DateTime.now().subtract(const Duration(days: 4)), shippingAddress: 'Hanoi', status: 'delivered', paymentMethod: 'cash', paymentStatus: 'paid'),
      OrderModel(id: 'ord6', customerId: 'cus5', items: [{'productId': 'p13', 'quantity': 1, 'price': 60}], subtotal: 60, shippingFee: 30, total: 90, orderDate: DateTime.now().subtract(const Duration(days: 5)), shippingAddress: 'Danang', status: 'cancelled', paymentMethod: 'card', paymentStatus: 'failed'),
      OrderModel(id: 'ord7', customerId: 'cus1', items: [{'productId': 'p5', 'quantity': 1, 'price': 50}], subtotal: 50, shippingFee: 30, total: 80, orderDate: DateTime.now().subtract(const Duration(days: 6)), shippingAddress: 'HCM', status: 'pending', paymentMethod: 'cash', paymentStatus: 'pending'),
      OrderModel(id: 'ord8', customerId: 'cus2', items: [{'productId': 'p8', 'quantity': 1, 'price': 25}], subtotal: 25, shippingFee: 30, total: 55, orderDate: DateTime.now().subtract(const Duration(days: 7)), shippingAddress: 'HCM', status: 'returned', paymentMethod: 'cash', paymentStatus: 'paid'),
    ];

    for (var o in orders) {
      batch.set(_db.collection('orders').doc(o.id), o.toMap());
    }

    await batch.commit(); // Thực thi tất cả cùng lúc
  }
}