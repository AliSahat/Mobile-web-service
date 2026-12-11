import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/book_model.dart';
import '../services/book_service.dart';
import '../services/order_service.dart';
import '../toko_buku_page.dart' show formatRupiah;

const _charcoalBg = Color(0xFF333333);
const _cardBg = Color(0xFF3D3D3D);
const _inputBg = Color(0xFF2A2A2A);
const _border = Color(0xFF4F4F4F);
const _amber = Color(0xFFF59E0B);
const _amberLight = Color(0xFFFCD34D);
const _onAmber = Color(0xFF1A1A1A);
const _badgeBg = Color(0xFF4A3718);
const _badgeText = Color(0xFFFDE68A);
const _textPrimary = Color(0xFFF5F5F5);
const _textMuted = Color(0xFFB0B0B0);
const _dangerText = Color(0xFFF87171);
const _dangerButton = Color(0xFFDC2626);

class BooksPage extends StatefulWidget {
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  static const List<String> _categories = [
    'Pemrograman',
    'Novel',
    'Sains',
    'Bisnis',
    'Umum',
  ];

  final BookService _bookService = BookService();
  final OrderService _orderService = OrderService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategoryFilter = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? _dangerButton : const Color(0xFF2B2B2B),
          content: Text(
            message,
            style: GoogleFonts.poppins(fontSize: 13, color: _textPrimary),
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _border),
          ),
        ),
      );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      errorText: errorText,
      filled: true,
      fillColor: _inputBg,
      prefixIcon: Icon(icon, color: _amberLight, size: 20),
      labelStyle: GoogleFonts.poppins(fontSize: 13, color: _textMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _amber, width: 1.5),
      ),
    );
  }

  Future<void> _openBookForm({BookModel? existingBook}) async {
    final titleController = TextEditingController(
      text: existingBook?.title ?? '',
    );
    final authorController = TextEditingController(
      text: existingBook?.author ?? '',
    );
    final priceController = TextEditingController(
      text: existingBook != null ? existingBook.price.toString() : '',
    );
    final stockController = TextEditingController(
      text: existingBook != null ? existingBook.stock.toString() : '',
    );

    var selectedCategory =
        (existingBook != null && _categories.contains(existingBook.category))
            ? existingBook.category
            : 'Umum';

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) {
          var isSaving = false;
          String? errorText;

          return StatefulBuilder(
            builder: (context, setSheetState) {
              final bottomInset = MediaQuery.of(context).viewInsets.bottom;

              return Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: _charcoalBg,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border(
                        top: BorderSide(color: _border, width: 1),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      12,
                      20,
                      20 + bottomInset,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 38,
                              height: 4,
                              decoration: BoxDecoration(
                                color: _border,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            existingBook == null
                                ? 'Tambah Buku Baru'
                                : 'Edit Data Buku',
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: titleController,
                            textInputAction: TextInputAction.next,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: _textPrimary,
                            ),
                            decoration: _fieldDecoration(
                              label: 'Judul Buku',
                              icon: Icons.menu_book_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: authorController,
                            textInputAction: TextInputAction.next,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: _textPrimary,
                            ),
                            decoration: _fieldDecoration(
                              label: 'Penulis',
                              icon: Icons.person_outline_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: selectedCategory,
                            decoration: _fieldDecoration(
                              label: 'Kategori Buku',
                              icon: Icons.category_outlined,
                            ),
                            dropdownColor: _cardBg,
                            iconEnabledColor: _textMuted,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: _textPrimary,
                            ),
                            items: _categories
                                .map(
                                  (category) => DropdownMenuItem<String>(
                                    value: category,
                                    child: Text(category),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setSheetState(() {
                                  selectedCategory = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: priceController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  textInputAction: TextInputAction.next,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: _textPrimary,
                                  ),
                                  decoration: _fieldDecoration(
                                    label: 'Harga (Rp)',
                                    icon: Icons.payments_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: stockController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: _textPrimary,
                                  ),
                                  decoration: _fieldDecoration(
                                    label: 'Stok',
                                    icon: Icons.inventory_2_outlined,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (errorText != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              errorText!,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: _dangerText,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _textMuted,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    side: const BorderSide(color: _border),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: isSaving
                                      ? null
                                      : () => Navigator.pop(sheetContext),
                                  child: Text(
                                    'Batal',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _amber,
                                    foregroundColor: _onAmber,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: isSaving
                                      ? null
                                      : () async {
                                          final title =
                                              titleController.text.trim();
                                          final author =
                                              authorController.text.trim();
                                          final price = int.tryParse(
                                            priceController.text.trim(),
                                          );
                                          final stock = int.tryParse(
                                            stockController.text.trim(),
                                          );

                                          if (title.isEmpty || author.isEmpty) {
                                            setSheetState(() {
                                              errorText =
                                                  'Judul dan penulis wajib diisi.';
                                            });
                                            return;
                                          }
                                          if (price == null ||
                                              price <= 0 ||
                                              stock == null ||
                                              stock < 0) {
                                            setSheetState(() {
                                              errorText =
                                                  'Masukkan harga (> 0) dan stok (>= 0) yang valid.';
                                            });
                                            return;
                                          }

                                          setSheetState(() {
                                            isSaving = true;
                                            errorText = null;
                                          });

                                          try {
                                            if (existingBook == null) {
                                              await _bookService.addBook(
                                                title: title,
                                                author: author,
                                                price: price,
                                                stock: stock,
                                                category: selectedCategory,
                                              );
                                            } else {
                                              await _bookService.updateBook(
                                                BookModel(
                                                  id: existingBook.id,
                                                  title: title,
                                                  author: author,
                                                  price: price,
                                                  stock: stock,
                                                  category: selectedCategory,
                                                  createdAt:
                                                      existingBook.createdAt,
                                                ),
                                              );
                                            }
                                            if (sheetContext.mounted) {
                                              Navigator.pop(sheetContext);
                                            }
                                            _showSnack(
                                              existingBook == null
                                                  ? 'Buku berhasil ditambahkan'
                                                  : 'Data buku diperbarui',
                                            );
                                          } catch (e) {
                                            if (sheetContext.mounted) {
                                              setSheetState(() {
                                                isSaving = false;
                                                errorText =
                                                    'Gagal menyimpan: $e';
                                              });
                                            }
                                          }
                                        },
                                  child: isSaving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: _onAmber,
                                          ),
                                        )
                                      : Text(
                                          'Simpan',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      titleController.dispose();
      authorController.dispose();
      priceController.dispose();
      stockController.dispose();
    }
  }

  Future<void> _openOrderSheet(BookModel book) async {
    final buyerController = TextEditingController();
    final qtyController = TextEditingController(text: '1');

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) {
          var isSubmitting = false;
          String? errorText;

          return StatefulBuilder(
            builder: (context, setSheetState) {
              final bottomInset = MediaQuery.of(context).viewInsets.bottom;
              final qty = int.tryParse(qtyController.text.trim()) ?? 0;
              final total = qty > 0 ? book.price * qty : 0;

              void updateQty(int nextQty) {
                final clamped = nextQty.clamp(1, book.stock);
                qtyController.text = clamped.toString();
                qtyController.selection = TextSelection.fromPosition(
                  TextPosition(offset: qtyController.text.length),
                );
                setSheetState(() {});
              }

              return Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: _charcoalBg,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border(
                        top: BorderSide(color: _border, width: 1),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      12,
                      20,
                      20 + bottomInset,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 38,
                              height: 4,
                              decoration: BoxDecoration(
                                color: _border,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Pesan Buku',
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${formatRupiah(book.price)} • Tersedia ${book.stock} eks.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    color: _textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: buyerController,
                            textInputAction: TextInputAction.next,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: _textPrimary,
                            ),
                            decoration: _fieldDecoration(
                              label: 'Nama Pembeli',
                              icon: Icons.person_outline_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: qtyController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: (_) => setSheetState(() {}),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: _textPrimary,
                                  ),
                                  decoration: _fieldDecoration(
                                    label: 'Jumlah Beli',
                                    icon: Icons.shopping_bag_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _StepperButton(
                                icon: Icons.remove_rounded,
                                onTap: qty > 1
                                    ? () => updateQty(qty - 1)
                                    : null,
                              ),
                              const SizedBox(width: 6),
                              _StepperButton(
                                icon: Icons.add_rounded,
                                onTap: qty < book.stock
                                    ? () => updateQty(qty + 1)
                                    : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: _badgeBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Bayar',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: _badgeText,
                                  ),
                                ),
                                Text(
                                  formatRupiah(total),
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: _textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (errorText != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              errorText!,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: _dangerText,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _textMuted,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    side: const BorderSide(color: _border),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: isSubmitting
                                      ? null
                                      : () => Navigator.pop(sheetContext),
                                  child: Text(
                                    'Batal',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _amber,
                                    foregroundColor: _onAmber,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: isSubmitting
                                      ? null
                                      : () async {
                                          final buyerName =
                                              buyerController.text.trim();
                                          final quantity = int.tryParse(
                                                qtyController.text.trim(),
                                              ) ??
                                              0;

                                          if (buyerName.isEmpty) {
                                            setSheetState(() {
                                              errorText =
                                                  'Nama pembeli wajib diisi.';
                                            });
                                            return;
                                          }
                                          if (quantity <= 0 ||
                                              quantity > book.stock) {
                                            setSheetState(() {
                                              errorText =
                                                  'Jumlah harus 1–${book.stock}.';
                                            });
                                            return;
                                          }

                                          setSheetState(() {
                                            isSubmitting = true;
                                            errorText = null;
                                          });

                                          try {
                                            await _orderService.createOrder(
                                              book: book,
                                              buyerName: buyerName,
                                              quantity: quantity,
                                            );
                                            if (sheetContext.mounted) {
                                              Navigator.pop(sheetContext);
                                            }
                                            _showSnack(
                                              'Pesanan berhasil dibuat!',
                                            );
                                          } catch (e) {
                                            if (sheetContext.mounted) {
                                              setSheetState(() {
                                                isSubmitting = false;
                                                errorText = e.toString();
                                              });
                                            }
                                          }
                                        },
                                  child: isSubmitting
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: _onAmber,
                                          ),
                                        )
                                      : Text(
                                          'Konfirmasi Pesan',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      buyerController.dispose();
      qtyController.dispose();
    }
  }

  Future<void> _confirmDelete(BookModel book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: _border),
        ),
        title: Text(
          'Hapus Buku',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
        ),
        content: Text(
          'Yakin ingin menghapus "${book.title}" dari katalog?',
          style: GoogleFonts.poppins(fontSize: 13.5, color: _textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(color: _textMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _dangerButton,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await _bookService.deleteBook(book.id);
      _showSnack('Buku berhasil dihapus');
    } catch (e) {
      _showSnack('Gagal menghapus buku: $e', isError: true);
    }
  }

  Future<void> _openCategoryFilterDialog() async {
    const filterOptions = ['Semua', ..._categories];

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _border),
        ),
        title: Text(
          'Filter Kategori',
          style: GoogleFonts.poppins(
            fontSize: 16.5,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
        ),
        contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: filterOptions.map((category) {
              final isSelected = _selectedCategoryFilter == category;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: isSelected
                      ? _amber.withValues(alpha: 0.14)
                      : Colors.transparent,
                  title: Text(
                    category,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? _amberLight : _textPrimary,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: _amberLight, size: 20)
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedCategoryFilter = category;
                    });
                    Navigator.pop(dialogContext);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFilterActive = _selectedCategoryFilter != 'Semua';

    return Scaffold(
      backgroundColor: _charcoalBg,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _amber,
        foregroundColor: _onAmber,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        onPressed: () => _openBookForm(),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Tambah Buku',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.trim().toLowerCase();
                      });
                    },
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      color: _textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari judul, penulis, atau kategori...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: _textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: _amberLight,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                color: _textMuted,
                                size: 20,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: _cardBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: _border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: _border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: _amber, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Tooltip(
                  message: isFilterActive
                      ? 'Filter: $_selectedCategoryFilter'
                      : 'Filter Kategori',
                  child: Material(
                    color: isFilterActive ? _amber : _cardBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isFilterActive ? _amber : _border,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _openCategoryFilterDialog,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.filter_list_rounded,
                          color: isFilterActive ? _onAmber : _amberLight,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<BookModel>>(
              stream: _bookService.getBooksStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _amberLight),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Terjadi kesalahan: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: _textMuted,
                        ),
                      ),
                    ),
                  );
                }

                final allBooks = snapshot.data ?? [];
                final filteredBooks = allBooks.where((b) {
                  final matchesCategory = _selectedCategoryFilter == 'Semua' ||
                      b.category == _selectedCategoryFilter;
                  if (!matchesCategory) return false;
                  if (_searchQuery.isEmpty) return true;
                  return b.title.toLowerCase().contains(_searchQuery) ||
                      b.author.toLowerCase().contains(_searchQuery) ||
                      b.category.toLowerCase().contains(_searchQuery);
                }).toList();

                if (allBooks.isEmpty) {
                  return const _EmptyBooksView(
                    message:
                        'Katalog buku masih kosong.\nTekan "Tambah Buku" untuk memulai.',
                  );
                }
                if (filteredBooks.isEmpty) {
                  return const _EmptyBooksView(
                    message: 'Tidak ada buku yang cocok dengan filter ini.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
                  itemCount: filteredBooks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final book = filteredBooks[index];
                    return _BookCard(
                      book: book,
                      onOrder: book.stock > 0
                          ? () => _openOrderSheet(book)
                          : null,
                      onEdit: () => _openBookForm(existingBook: book),
                      onDelete: () => _confirmDelete(book),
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

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _inputBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 48,
          child: Icon(
            icon,
            size: 20,
            color: onTap == null ? const Color(0xFF666666) : _textPrimary,
          ),
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({
    required this.book,
    required this.onOrder,
    required this.onEdit,
    required this.onDelete,
  });

  final BookModel book;
  final VoidCallback? onOrder;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = book.stock <= 0;

    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _inputBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: _amberLight,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  book.category,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _badgeText,
                  ),
                ),
              ),
            ],
          ),
          Divider(
            color: _border.withValues(alpha: 0.65),
            height: 20,
            thickness: 1,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatRupiah(book.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _amber,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isOutOfStock
                            ? _dangerButton.withValues(alpha: 0.22)
                            : _inputBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isOutOfStock ? 'Habis' : 'Stok: ${book.stock}',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isOutOfStock ? _dangerText : _textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 36,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _amber,
                        foregroundColor: _onAmber,
                        disabledBackgroundColor: _inputBg,
                        disabledForegroundColor: _textMuted,
                        elevation: 0,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: onOrder,
                      icon: const Icon(Icons.shopping_cart_outlined, size: 16),
                      label: Text(
                        'Pesan',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CardActionIcon(
                    tooltip: 'Edit',
                    icon: Icons.edit_outlined,
                    color: _amberLight,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: 8),
                  _CardActionIcon(
                    tooltip: 'Hapus',
                    icon: Icons.delete_outline,
                    color: _dangerText,
                    onTap: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardActionIcon extends StatelessWidget {
  const _CardActionIcon({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _inputBg,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, color: color, size: 18),
          ),
        ),
      ),
    );
  }
}

class _EmptyBooksView extends StatelessWidget {
  const _EmptyBooksView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _cardBg,
                shape: BoxShape.circle,
                border: Border.all(color: _border),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: _amberLight,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: _textMuted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
