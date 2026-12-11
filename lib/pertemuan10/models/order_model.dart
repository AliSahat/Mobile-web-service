import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String bookId;
  final String bookTitle;
  final String buyerName;
  final int quantity;
  final int unitPrice;
  final int totalPrice;
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.buyerName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.createdAt,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> data) {
    final rawCreatedAt = data['createdAt'];

    return OrderModel(
      id: id,
      bookId: (data['bookId'] ?? '').toString(),
      bookTitle: (data['bookTitle'] ?? '').toString(),
      buyerName: (data['buyerName'] ?? '').toString(),
      quantity: (data['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (data['unitPrice'] as num?)?.toInt() ?? 0,
      totalPrice: (data['totalPrice'] as num?)?.toInt() ?? 0,
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookId': bookId,
      'bookTitle': bookTitle,
      'buyerName': buyerName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
    };
  }
}
