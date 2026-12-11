# Prompt Eksekusi Tugas: Integrasi Cloud Firestore pada Flutter (Fitur Kategori Buku)

## 1. Peran & Konteks
Bertindaklah sebagai **Senior Flutter & Firebase Developer**. Saya sedang mengerjakan proyek **Aplikasi Toko Buku Online** (Praktikum Mobile & Web Service - Pertemuan 10) yang terintegrasi dengan **Cloud Firestore**.

Struktur file proyek saat ini:
- `lib/main.dart`
- `lib/models/book_model.dart`
- `lib/models/order_model.dart`
- `lib/services/book_service.dart`
- `lib/services/order_service.dart`
- `lib/pages/books_page.dart`
- `lib/pages/orders_page.dart`

## 2. Tujuan Tugas
Tambahkan fitur **Kategori Buku (`category`)** pada aplikasi Toko Buku Online agar setiap buku di katalog memiliki label kategori (contoh: `Pemrograman`, `Novel`, `Sains`, `Bisnis`, `Umum`), serta dapat dipilih melalui form tambah/edit buku dan tersimpan di Cloud Firestore.

## 3. Spesifikasi Perubahan Teknis

Lakukan modifikasi pada file-file berikut dengan tetap menjaga konsistensi desain UI (Material 3, palet warna `#1E3A8A`, `#FDF8EE`, `#FFFDF9`, `#D97706`) dan tidak merusak fitur yang sudah ada:

### A. `lib/models/book_model.dart`
1. Tambahkan properti `final String category;` pada class `BookModel`.
2. Perbarui constructor `BookModel` untuk menyertakan `required this.category`.
3. Perbarui `BookModel.fromMap`:
   - Ambil nilai `data['category']`.
   - **Penting (Backward Compatibility):** Jika field `category` bernilai `null` atau kosong pada dokumen Firestore lama, berikan nilai default `'Umum'`.
4. Perbarui `toMap()` agar menyertakan `'category': category`.

### B. `lib/services/book_service.dart`
1. Perbarui method `addBook()` agar menerima parameter `required String category` dan menyimpannya ke koleksi `'books'` di Firestore dengan key `'category'`.
2. Pastikan `updateBook(BookModel book)` tetap berfungsi otomatis memperbarui field `category` melalui `book.toMap()`.

### C. `lib/pages/books_page.dart`
1. Tambahkan daftar konstanta kategori:
   ```dart
   static const List<String> _categories = [
     'Pemrograman',
     'Novel',
     'Sains',
     'Bisnis',
     'Umum',
   ];
   ```
2. **Form Tambah & Edit Buku (`_openBookForm`)**:
   - Tambahkan input kategori menggunakan `DropdownButtonFormField<String>` (gunakan `StatefulBuilder` jika diperlukan agar state dropdown di dalam `showModalBottomSheet` reaktif).
   - Atur nilai awal: jika `existingBook != null` dan kategorinya ada di `_categories`, gunakan `existingBook.category`; jika tidak, default ke `'Umum'`.
   - Samakan styling dengan `TextField` lainnya (`filled: true`, `fillColor: Color(0xFFFFFDF9)`, `borderRadius: BorderRadius.circular(12)`, `prefixIcon: Icon(Icons.category_outlined)`).
   - Kirim nilai `selectedCategory` saat memanggil `_bookService.addBook(...)` maupun saat membuat objek `BookModel` di `_bookService.updateBook(...)`.
3. **Tampilan Kartu Buku (`ListView.separated`)**:
   - Tampilkan label/badge kategori (`book.category`) pada setiap kartu buku di katalog (misalnya di dalam `Row` bersama harga dan stok, atau di bawah nama penulis).
   - Gunakan styling badge yang rapi dan serasi dengan tema (contoh: background `Color(0xFFE0E7FF)`, teks `Color(0xFF1E3A8A)`, `borderRadius: BorderRadius.circular(8)`).
4. **Peningkatan Pencarian (Opsional tapi disarankan)**:
   - Perbarui filter pencarian `_searchQuery` agar pengguna juga bisa mencari buku berdasarkan kategori (`b.category.toLowerCase().contains(_searchQuery)`).

## 4. Batasan & Aturan
- **Jangan ubah** alur transaksi pesanan (`OrderService.createOrder` dengan `WriteBatch`), pengurangan stok, penghapusan buku, maupun tampilan `orders_page.dart`.
- Pastikan tidak ada error kompilasi, warning null-safety, atau bug UI (seperti overflow pada `Row`).

## 5. Output yang Diharapkan
Setelah menerapkan perubahan pada kode:
1. Berikan **ringkasan potongan kode (code snippets)** yang ditambahkan/diubah per file (untuk keperluan lampiran laporan tugas).
2. Berikan **panduan pengujian singkat** untuk memastikan fitur berjalan lancar sebelum saya mengambil screenshot untuk laporan.

---

## 6. Checklist Pengumpulan Tugas (Deadline: 18 Desember 2026)
Pastikan hal-hal berikut sudah siap dilampirkan ke e-learning setelah kode selesai dijalankan:
- [ ] **Lampiran 1:** Potongan kode yang ditambahkan untuk fitur kategori buku (`book_model.dart`, `book_service.dart`, `books_page.dart`).
- [ ] **Lampiran 2:** Screenshot aplikasi saat dijalankan: halaman utama katalog & halaman riwayat pemesanan.
- [ ] **Lampiran 3:** Screenshot form tambah/edit buku yang menampilkan field dropdown kategori.
- [ ] **Lampiran 4:** Screenshot daftar buku di aplikasi yang menampilkan badge kategori beserta dokumennya di Cloud Firestore (koleksi `books` dengan field `category`).
- [ ] **Lampiran 5:** Screenshot riwayat transaksi pemesanan buku di Cloud Firestore (koleksi `orders`).