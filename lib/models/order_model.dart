import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String customerId;
  final List<Map<String, dynamic>> items; // Danh sách sản phẩm (Array of Maps)
  final double subtotal;
  final double shippingFee;
  final double total;
  final DateTime orderDate;
  final String shippingAddress;
  final String status; // pending, confirmed, processing, shipped, delivered, cancelled
  final String paymentMethod;
  final String paymentStatus;
  final String? notes;

  OrderModel({
    required this.id,
    required this.customerId,
    required this.items,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.orderDate,
    required this.shippingAddress,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'items': items,
      'subtotal': subtotal,
      'shippingFee': shippingFee,
      'total': total,
      'orderDate': Timestamp.fromDate(orderDate),
      'shippingAddress': shippingAddress,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'notes': notes,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String documentId) {
    return OrderModel(
      id: documentId,
      customerId: map['customerId'] ?? '',
      // Convert List<dynamic> từ Firebase thành List<Map<String, dynamic>>
      items: List<Map<String, dynamic>>.from(map['items'] ?? []),
      subtotal: (map['subtotal'] is int) ? (map['subtotal'] as int).toDouble() : (map['subtotal'] ?? 0.0),
      shippingFee: (map['shippingFee'] is int) ? (map['shippingFee'] as int).toDouble() : (map['shippingFee'] ?? 0.0),
      total: (map['total'] is int) ? (map['total'] as int).toDouble() : (map['total'] ?? 0.0),
      orderDate: (map['orderDate'] as Timestamp).toDate(),
      shippingAddress: map['shippingAddress'] ?? '',
      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'cash',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      notes: map['notes'],
    );
  }
}