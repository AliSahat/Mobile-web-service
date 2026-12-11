import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_model.dart';

class BookService {
  CollectionReference<Map<String, dynamic>> get _booksRef =>
      FirebaseFirestore.instance.collection('books');

  Stream<List<BookModel>> getBooksStream() {
    return _booksRef.snapshots().map((snapshot) {
      final books = snapshot.docs
          .map((doc) => BookModel.fromMap(doc.id, doc.data()))
          .toList();
      books.sort((a, b) {
        final timeA = a.createdAt;
        final timeB = b.createdAt;
        if (timeA == null && timeB == null) return 0;
        if (timeA == null) return 1;
        if (timeB == null) return -1;
        return timeB.compareTo(timeA);
      });
      return books;
    });
  }

  Future<void> addBook({
    required String title,
    required String author,
    required int price,
    required int stock,
    required String category,
  }) async {
    await _booksRef.add({
      'title': title.trim(),
      'author': author.trim(),
      'price': price,
      'stock': stock,
      'category': category.trim().isEmpty ? 'Umum' : category.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateBook(BookModel book) async {
    await _booksRef.doc(book.id).update(book.toMap());
  }

  Future<void> deleteBook(String bookId) async {
    await _booksRef.doc(bookId).delete();
  }
}
