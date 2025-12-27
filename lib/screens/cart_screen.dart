import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<String, dynamic>> _cartItems = [];
  final _orderRepo = OrderRepository();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  // Tải giỏ hàng
  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> cartList = prefs.getStringList('cart') ?? [];
    setState(() {
      _cartItems = cartList.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    });
  }

  // Lưu lại giỏ hàng sau khi sửa đổi
  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> newCartList = _cartItems.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('cart', newCartList);
  }

  // Thay đổi số lượng
  void _updateQuantity(int index, int change) {
    setState(() {
      int newQty = _cartItems[index]['quantity'] + change;
      int maxStock = _cartItems[index]['maxStock'];

      if (newQty > 0 && newQty <= maxStock) {
        _cartItems[index]['quantity'] = newQty;
        _saveCart();
      } else if (newQty == 0) {
        // Xóa sản phẩm nếu giảm về 0
        _cartItems.removeAt(index);
        _saveCart();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Không đủ hàng trong kho!")));
      }
    });
  }

  // Tính tổng tiền
  double get _subtotal => _cartItems.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));
  double get _shippingFee => 30.0; // Phí ship cố định 30k
  double get _total => _subtotal + _shippingFee;

  // Xử lý Đặt hàng
  Future<void> _placeOrder() async {
    if (_cartItems.isEmpty) return;
    
    // Hiển thị dialog xác nhận địa chỉ
    final prefs = await SharedPreferences.getInstance();
    String address = prefs.getString('userAddress') ?? "";
    final addressController = TextEditingController(text: address);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 16, right: 16, top: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Xác nhận đặt hàng", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(labelText: "Địa chỉ giao hàng", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            const Text("Phương thức thanh toán: Tiền mặt (Cash)", style: TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _submitOrder(addressController.text);
                },
                child: const Text("XÁC NHẬN ĐẶT HÀNG"),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _submitOrder(String address) async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      
      if (userId == null) throw Exception("Bạn chưa đăng nhập");

      // Chuẩn bị Items chuẩn format cho OrderModel
      List<Map<String, dynamic>> orderItems = _cartItems.map((item) => {
        'productId': item['productId'],
        'productName': item['name'], // Lưu tên để sau này hiển thị cho nhanh
        'quantity': item['quantity'],
        'price': item['price'],
      }).toList();

      final newOrder = OrderModel(
        id: '', // Firebase tự sinh
        customerId: userId,
        items: orderItems,
        subtotal: _subtotal,
        shippingFee: _shippingFee,
        total: _total,
        orderDate: DateTime.now(),
        shippingAddress: address,
        status: 'pending',
        paymentMethod: 'cash',
        paymentStatus: 'pending',
      );

      await _orderRepo.createOrder(newOrder);

      // Xóa giỏ hàng sau khi đặt thành công
      await prefs.remove('cart');
      setState(() => _cartItems = []);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đặt hàng thành công!")));
        Navigator.pop(context); // Quay về Home
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Scaffold(
      appBar: AppBar(title: const Text("Giỏ hàng")),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _cartItems.isEmpty 
          ? const Center(child: Text("Giỏ hàng trống"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: ListTile(
                          leading: Container(width: 50, height: 50, color: Colors.grey[200], child: const Icon(Icons.image)),
                          title: Text(item['name'], maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(currencyFormat.format(item['price'] * 1000)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => _updateQuantity(index, -1)),
                              Text("${item['quantity']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => _updateQuantity(index, 1)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 5)]),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Tạm tính:"), Text(currencyFormat.format(_subtotal * 1000))]),
                      const SizedBox(height: 5),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Phí ship:"), Text(currencyFormat.format(_shippingFee * 1000))]),
                      const Divider(),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text("TỔNG CỘNG:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), 
                        Text(currencyFormat.format(_total * 1000), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red))
                      ]),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _placeOrder,
                          child: const Text("ĐẶT HÀNG NGAY"),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
    );
  }
}