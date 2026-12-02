import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final String size;
  final int price;
  final int quantity;

  OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.price,
    required this.quantity,
  });

  int get subtotal => price * quantity;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'size': size,
        'price': price,
        'quantity': quantity,
      };

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      size: map['size'] ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userEmail;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final String courier;
  final String paymentMethod;
  final List<OrderItemModel> items;
  final int subtotal;
  final int tax;
  final int courierFee;
  final int grandTotal;
  final String status;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    required this.courier,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.courierFee,
    required this.grandTotal,
    this.status = 'Selesai',
    required this.createdAt,
  });

  String get formattedDate {
    try {
      final formatter = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
      return formatter.format(createdAt);
    } catch (_) {
      return DateFormat('dd MMM yyyy, HH:mm').format(createdAt);
    }
  }

  String get formattedTotal {
    final f = grandTotal.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $f';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userEmail': userEmail,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'shippingAddress': shippingAddress,
      'courier': courier,
      'paymentMethod': paymentMethod,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'courierFee': courierFee,
      'grandTotal': grandTotal,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    DateTime parsedDate = DateTime.now();
    final rawDate = map['createdAt'];
    if (rawDate != null) {
      if (rawDate is Timestamp) {
        parsedDate = rawDate.toDate();
      } else if (rawDate is String) {
        parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
      }
    }
    return OrderModel(
      id: docId ?? map['id'] ?? '',
      userId: map['userId'] ?? '',
      userEmail: map['userEmail'] ?? '',
      recipientName: map['recipientName'] ?? 'Pembeli',
      recipientPhone: map['recipientPhone'] ?? '',
      shippingAddress: map['shippingAddress'] ?? '',
      courier: map['courier'] ?? 'Reguler',
      paymentMethod: map['paymentMethod'] ?? 'COD',
      items: (map['items'] as List<dynamic>? ?? [])
          .map((item) => OrderItemModel.fromMap(item as Map<String, dynamic>))
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
      tax: (map['tax'] as num?)?.toInt() ?? 0,
      courierFee: (map['courierFee'] as num?)?.toInt() ?? 0,
      grandTotal: (map['grandTotal'] as num?)?.toInt() ?? 0,
      status: map['status'] ?? 'Selesai',
      createdAt: parsedDate,
    );
  }
}
