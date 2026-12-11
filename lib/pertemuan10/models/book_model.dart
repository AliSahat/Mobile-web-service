import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String id;
  final String title;
  final String author;
  final int price;
  final int stock;
  final String category;
  final DateTime? createdAt;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.stock,
    required this.category,
    this.createdAt,
  });

  factory BookModel.fromMap(String id, Map<String, dynamic> data) {
    final rawCategory = data['category']?.toString().trim();
    final rawCreatedAt = data['createdAt'];

    return BookModel(
      id: id,
      title: (data['title'] ?? '').toString(),
      author: (data['author'] ?? '').toString(),
      price: (data['price'] as num?)?.toInt() ?? 0,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      category: (rawCategory == null || rawCategory.isEmpty)
          ? 'Umum'
          : rawCategory,
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'price': price,
      'stock': stock,
      'category': category,
    };
  }
}
