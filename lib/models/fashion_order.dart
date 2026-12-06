import 'clothing.dart';

class FashionOrder {
  FashionOrder({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.createdAt,
    this.paymentMethod = 'Paiement Ã  la livraison',
    this.customerName = '',
    this.customerPhone = '',
    this.deliveryAddress = '',
    this.status = 'À confirmer',
    this.paymentStatus = 'Non payé',
  });

  final String id;
  final String userId;
  final List<Clothing> items;
  final double total;
  final DateTime createdAt;
  String status;
  final String paymentStatus;
  final String paymentMethod;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'items': items.map((item) => item.toJson()).toList(),
    'total': total,
    'createdAt': createdAt.toIso8601String(),
    'status': status,
    'paymentStatus': paymentStatus,
    'paymentMethod': paymentMethod,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'deliveryAddress': deliveryAddress,
  };
}
