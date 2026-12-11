import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_model.dart';
import '../models/order_model.dart';

class OrderService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _booksRef =>
      _db.collection('books');

  CollectionReference<Map<String, dynamic>> get _ordersRef =>
      _db.collection('orders');

  Stream<List<OrderModel>> getOrdersStream() {
    return _ordersRef.snapshots().map((snapshot) {
      final orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
          .toList();
      orders.sort((a, b) {
        final timeA = a.createdAt;
        final timeB = b.createdAt;
        if (timeA == null && timeB == null) return 0;
        if (timeA == null) return 1;
        if (timeB == null) return -1;
        return timeB.compareTo(timeA);
      });
      return orders;
    });
  }

  Future<void> createOrder({
    required BookModel book,
    required String buyerName,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      throw Exception('Jumlah pesanan harus minimal 1.');
    }

    final bookDocRef = _booksRef.doc(book.id);
    final bookSnapshot = await bookDocRef.get();
    if (!bookSnapshot.exists) {
      throw Exception('Buku tidak ditemukan di database.');
    }

    final latestData = bookSnapshot.data() ?? <String, dynamic>{};
    final currentStock = (latestData['stock'] as num?)?.toInt() ?? 0;
    if (currentStock < quantity) {
      throw Exception('Stok tidak mencukupi. Sisa stok: $currentStock.');
    }

    final unitPrice = (latestData['price'] as num?)?.toInt() ?? book.price;
    final totalPrice = unitPrice * quantity;
    final orderDocRef = _ordersRef.doc();

    final batch = _db.batch();
    batch.set(orderDocRef, {
      'bookId': book.id,
      'bookTitle': (latestData['title'] ?? book.title).toString(),
      'buyerName': buyerName.trim(),
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(bookDocRef, {
      'stock': currentStock - quantity,
    });

    await batch.commit();
  }
}
