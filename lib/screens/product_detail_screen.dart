import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';
import 'cart_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // Hàm thêm vào giỏ hàng (Lưu vào SharedPreferences)
  Future<void> _addToCart() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> cartList = prefs.getStringList('cart') ?? [];

    // Cấu trúc item trong giỏ
    Map<String, dynamic> cartItem = {
      'productId': widget.product.id,
      'name': widget.product.name,
      'price': widget.product.price,
      'imageUrl': widget.product.imageUrl,
      'quantity': 1,
      'maxStock': widget.product.stock,
    };

    // Kiểm tra tồn tại
    bool exists = false;
    List<Map<String, dynamic>> decodedCart = cartList
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
    
    for (var item in decodedCart) {
      if (item['productId'] == widget.product.id) {
        exists = true;
        if (item['quantity'] < widget.product.stock) {
          item['quantity'] += 1;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Đã đạt giới hạn tồn kho!"))
          );
          return;
        }
        break;
      }
    }

    if (!exists) {
      decodedCart.add(cartItem);
    }

    // Lưu lại
    List<String> newCartList = decodedCart.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('cart', newCartList);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Đã thêm vào giỏ hàng"),
          action: SnackBarAction(
            label: 'ĐẾN GIỎ HÀNG',
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => const CartScreen())
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    bool isOutOfStock = p.stock <= 0;

    return Scaffold(
      appBar: AppBar(title: const Text("Chi tiết sản phẩm")),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- PHẦN ĐÃ SỬA: Hiển thị ảnh thật ---
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12), // Bo góc cho đẹp
                    child: CachedNetworkImage(
                      imageUrl: p.imageUrl,
                      height: 300, // Chiều cao ảnh lớn
                      width: double.infinity,
                      fit: BoxFit.cover, // Cắt ảnh vừa khung
                      placeholder: (context, url) => Container(
                        height: 300,
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 300,
                        color: Colors.grey[200],
                        child: const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                      ),
                    ),
                  ),
                  // -------------------------------------
                  
                  const SizedBox(height: 16),
                  
                  // Tên và Giá
                  Text(p.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    currencyFormat.format(p.price * 1000), 
                    style: const TextStyle(fontSize: 22, color: Colors.red, fontWeight: FontWeight.bold)
                  ),
                  
                  const Divider(height: 30),
                  
                  // Thông tin chi tiết
                  _buildInfoRow("Thương hiệu", p.brand),
                  _buildInfoRow("Danh mục", p.category),
                  _buildInfoRow(
                    "Tình trạng", 
                    isOutOfStock ? "Hết hàng" : "Còn hàng (${p.stock})",
                    isHighlight: !isOutOfStock
                  ),
                  _buildInfoRow("Đánh giá", "${p.rating} ⭐ (${p.reviewCount} reviews)"),
                  
                  const SizedBox(height: 20),
                  const Text("Mô tả sản phẩm:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    p.description, 
                    style: const TextStyle(color: Colors.black87, height: 1.5, fontSize: 15)
                  ),
                ],
              ),
            ),
          ),
          
          // Nút Thêm vào giỏ (Ghim dưới đáy)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white, 
              boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.1))]
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isOutOfStock ? Colors.grey : Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: isOutOfStock ? null : _addToCart,
                child: Text(
                  isOutOfStock ? "HẾT HÀNG" : "THÊM VÀO GIỎ HÀNG", 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 15)),
          Text(
            value, 
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: 15,
              color: isHighlight ? Colors.green : Colors.black
            )
          ),
        ],
      ),
    );
  }
}