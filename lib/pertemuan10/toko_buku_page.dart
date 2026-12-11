import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pages/books_page.dart';
import 'pages/orders_page.dart';

const _charcoalBg = Color(0xFF333333);
const _barBg = Color(0xFF2B2B2B);
const _cardBg = Color(0xFF3D3D3D);
const _border = Color(0xFF4F4F4F);
const _floatingBorder = Color(0xFF525252);
const _barBorder = Color(0xFF454545);
const _amber = Color(0xFFF59E0B);
const _amberLight = Color(0xFFFCD34D);
const _textPrimary = Color(0xFFF5F5F5);
const _textMuted = Color(0xFFB0B0B0);

String formatRupiah(int amount) {
  final str = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    final reverseIndex = str.length - i;
    buffer.write(str[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write('.');
    }
  }
  final prefix = amount < 0 ? '-Rp ' : 'Rp ';
  return '$prefix$buffer';
}

String formatTanggal(DateTime? date) {
  if (date == null) return '-';
  final d = date.toLocal();
  final day = d.day.toString().padLeft(2, '0');
  final month = d.month.toString().padLeft(2, '0');
  final hour = d.hour.toString().padLeft(2, '0');
  final minute = d.minute.toString().padLeft(2, '0');
  return '$day/$month/${d.year} • $hour:$minute';
}

class TokoBukuPage extends StatefulWidget {
  const TokoBukuPage({super.key});

  @override
  State<TokoBukuPage> createState() => _TokoBukuPageState();
}

class _TokoBukuPageState extends State<TokoBukuPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isFirebaseReady = Firebase.apps.isNotEmpty;
    final darkBase = ThemeData.dark(useMaterial3: true);

    return Theme(
      data: darkBase.copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _amber,
          brightness: Brightness.dark,
          primary: _amber,
          secondary: _amberLight,
          surface: _cardBg,
        ),
        scaffoldBackgroundColor: _charcoalBg,
        textTheme: GoogleFonts.poppinsTextTheme(darkBase.textTheme),
      ),
      child: Scaffold(
        backgroundColor: _charcoalBg,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  _FloatingHeader(
                    selectedIndex: _selectedIndex,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: isFirebaseReady
                        ? IndexedStack(
                            index: _selectedIndex,
                            children: const [
                              BooksPage(),
                              OrdersPage(),
                            ],
                          )
                        : const _FirebaseSetupNotice(),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: isFirebaseReady
            ? Container(
                decoration: const BoxDecoration(
                  color: _barBg,
                  border: Border(
                    top: BorderSide(color: _barBorder, width: 1),
                  ),
                ),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    labelTextStyle: WidgetStateProperty.resolveWith((states) {
                      final selected = states.contains(WidgetState.selected);
                      return GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? _textPrimary : _textMuted,
                      );
                    }),
                  ),
                  child: NavigationBar(
                    selectedIndex: _selectedIndex,
                    backgroundColor: _barBg,
                    elevation: 0,
                    indicatorColor: _amber.withValues(alpha: 0.20),
                    onDestinationSelected: (index) {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(
                          Icons.menu_book_outlined,
                          color: _textMuted,
                        ),
                        selectedIcon: Icon(
                          Icons.menu_book_rounded,
                          color: _amberLight,
                        ),
                        label: 'Katalog',
                      ),
                      NavigationDestination(
                        icon: Icon(
                          Icons.receipt_long_outlined,
                          color: _textMuted,
                        ),
                        selectedIcon: Icon(
                          Icons.receipt_long_rounded,
                          color: _amberLight,
                        ),
                        label: 'Pesanan',
                      ),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _FloatingHeader extends StatelessWidget {
  const _FloatingHeader({
    required this.selectedIndex,
    required this.onBack,
  });

  final int selectedIndex;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final isCatalog = selectedIndex == 0;
    final title = isCatalog ? 'Katalog Buku' : 'Riwayat Pesanan';
    final icon = isCatalog
        ? Icons.menu_book_rounded
        : Icons.receipt_long_rounded;

    final floatingShadow = [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.30),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _barBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: _floatingBorder),
                  boxShadow: floatingShadow,
                ),
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onBack,
                    child: const Center(
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 17,
                        color: _textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 54),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _barBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _floatingBorder),
                  boxShadow: floatingShadow,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Row(
                    key: ValueKey(selectedIndex),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: _amberLight),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FirebaseSetupNotice extends StatelessWidget {
  const _FirebaseSetupNotice();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _amber.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: _amberLight,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Firebase Belum Terhubung',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Jalankan aplikasi di target Web (Chrome / web-server) atau '
              'Android yang sudah terkonfigurasi dengan Cloud Firestore.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                height: 1.5,
                color: _textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
