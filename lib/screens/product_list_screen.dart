import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/product_model.dart';
import '../utils/data_seeder.dart';
import 'login_screen.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'order_list_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";
  String _selectedCategory = "All";
  final List<String> _categories = ["All", "Electronics", "Clothing", "Food", "Books", "Toys"];

  // --- THÊM BIẾN LỌC GIÁ ---
  double _minPrice = 0;
  double _maxPrice = 10000; // Mặc định max thật cao
  // -------------------------

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  Future<void> _seedData() async {
    try {
      await DataSeeder().seedData();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã tạo xong 5 customers, 15 products, 8 orders!")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    }
  }

  // --- HÀM HIỆN DIALOG LỌC GIÁ ---
  void _showFilterDialog() {
    final minController = TextEditingController(text: _minPrice.toString());
    final maxController = TextEditingController(text: _maxPrice.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Lọc theo khoảng giá (\$)"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: minController,
              decoration: const InputDecoration(labelText: "Giá thấp nhất", suffixText: "\$"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: maxController,
              decoration: const InputDecoration(labelText: "Giá cao nhất", suffixText: "\$"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Reset về mặc định
              setState(() {
                _minPrice = 0;
                _maxPrice = 10000;
              });
              Navigator.pop(ctx);
            },
            child: const Text("Xóa lọc", style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _minPrice = double.tryParse(minController.text) ?? 0;
                _maxPrice = double.tryParse(maxController.text) ?? 10000;
              });
              Navigator.pop(ctx);
            },
            child: const Text("Áp dụng"),
          ),
        ],
      ),
    );
  }
  // ------------------------------

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Shop App", style: TextStyle(fontSize: 18)),
            Text("MSV: 2151061234", style: TextStyle(fontSize: 12)), 
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload, color: Colors.orange),
            tooltip: "Tạo Data Mẫu",
            onPressed: _seedData,
          ),
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: "Đơn hàng",
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderListScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            tooltip: "Giỏ hàng",
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: Column(
        children: [
          // KHUNG TÌM KIẾM & LỌC
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: "Tìm tên, hãng...",
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onChanged: (val) => setState(() => _searchText = val.toLowerCase()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // NÚT LỌC GIÁ
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.filter_list),
                        tooltip: "Lọc giá",
                        onPressed: _showFilterDialog,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // DROPDOWN CATEGORY
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: "Danh mục sản phẩm",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  ),
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val!),
                ),
                // HIỂN THỊ TRẠNG THÁI LỌC GIÁ (Nếu có)
                if (_minPrice > 0 || _maxPrice < 10000)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                        const SizedBox(width: 5),
                        Text("Đang lọc giá: \$${_minPrice.toInt()} - \$${_maxPrice.toInt()}", 
                          style: const TextStyle(color: Colors.blue, fontStyle: FontStyle.italic)),
                      ],
                    ),
                  )
              ],
            ),
          ),

          // DANH SÁCH SẢN PHẨM
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('products').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text("Lỗi tải dữ liệu"));
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                
                final docs = snapshot.data!.docs;
                final allProducts = docs.map((doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();

                // --- LOGIC LỌC TỔNG HỢP ---
                final filteredProducts = allProducts.where((p) {
                  // 1. Lọc theo tên/hãng
                  final matchesSearch = p.name.toLowerCase().contains(_searchText) || p.brand.toLowerCase().contains(_searchText);
                  // 2. Lọc theo danh mục
                  final matchesCategory = _selectedCategory == "All" || p.category == _selectedCategory;
                  // 3. Lọc theo giá (Bổ sung mới)
                  final matchesPrice = p.price >= _minPrice && p.price <= _maxPrice;

                  return matchesSearch && matchesCategory && matchesPrice;
                }).toList();
                // --------------------------

                if (filteredProducts.isEmpty) return const Center(child: Text("Không tìm thấy sản phẩm phù hợp"));

                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72, 
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    final isOutOfStock = product.stock <= 0;

                    return GestureDetector(
                      onTap: () {
                         Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)));
                      },
                      child: Card(
                        elevation: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  // --- PHẦN SỬA ĐỔI: Dùng CachedNetworkImage ---
                                  SizedBox(
                                    width: double.infinity,
                                    height: double.infinity,
                                    child: CachedNetworkImage(
                                      imageUrl: product.imageUrl, // Lấy link ảnh từ model
                                      fit: BoxFit.cover,          // Cắt ảnh cho vừa khít khung
                                      placeholder: (context, url) => const Center(
                                        child: CircularProgressIndicator(strokeWidth: 2), // Vòng quay loading
                                      ),
                                      errorWidget: (context, url, error) => const Center(
                                        child: Icon(Icons.error, color: Colors.red), // Hiện lỗi nếu link hỏng
                                      ),
                                    ),
                                  ),
                                  // ---------------------------------------------

                                  // Giữ nguyên Badge "HẾT HÀNG"
                                  if (isOutOfStock)
                                    Positioned(
                                      top: 5, right: 5,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        color: Colors.red,
                                        child: const Text(
                                          "HẾT HÀNG", 
                                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(product.brand, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(currencyFormat.format(product.price * 1000), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                                      Row(
                                        children: [
                                          const Icon(Icons.star, size: 14, color: Colors.amber),
                                          Text(product.rating.toString(), style: const TextStyle(fontSize: 12)),
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}