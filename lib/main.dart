import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';

import 'pertemuan2/menu_pertemuan2.dart';
import 'pertemuan3/menu_pertemuan3.dart';
import 'pertemuan4/menu_pertemuan4.dart';
import 'pertemuan5/menu_pertemuan5.dart';
import 'pertemuan6/menu_pertemuan6.dart';
import 'pertemuan7/menu_pertemuan7.dart';
import 'pertemuan8/menu_pertemuan8.dart';
import 'pertemuan9/menu_pertemuan9.dart';
import 'pertemuan10/menu_pertemuan10.dart';
import 'pertemuan11/menu_pertemuan11.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: kIsWeb ? DefaultFirebaseOptions.web : null,
    );
  } catch (e) {
    debugPrint('Firebase belum dikonfigurasi: $e');
  }
  runApp(DevicePreview(enabled: true, builder: (context) => const MyApp()));
}

class AppColors {
  static const primary = Color(0xFF6C5CE7);
  static const secondary = Color(0xFFA29BFE);
  static const background = Color(0xFFF7F7FB);
  static const textDark = Color(0xFF1E1E2D);
  static const textMuted = Color(0xFF8A8AA0);
  static const logoPath = 'assets/logo.jpeg';
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseText = GoogleFonts.poppinsTextTheme();

    return MaterialApp(
      title: 'Mobile & Web Service',
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        textTheme: baseText,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      home: const MenuUtamaPage(),
    );
  }
}

class _Pertemuan {
  const _Pertemuan({
    required this.number,
    required this.title,
    required this.taskCount,
    required this.icon,
    required this.colors,
    required this.page,
  });

  final int number;
  final String title;
  final int taskCount;
  final IconData icon;
  final List<Color> colors;
  final Widget page;
}

class MenuUtamaPage extends StatelessWidget {
  const MenuUtamaPage({super.key});

  static const _items = [
    _Pertemuan(
      number: 2,
      title: 'Pertemuan 2',
      taskCount: 1,
      icon: Icons.menu_book_rounded,
      colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
      page: MenuPertemuan2Page(),
    ),
    _Pertemuan(
      number: 3,
      title: 'Pertemuan 3',
      taskCount: 5,
      icon: Icons.widgets_rounded,
      colors: [Color(0xFF00B894), Color(0xFF55EFC4)],
      page: MenuPertemuan3Page(),
    ),
    _Pertemuan(
      number: 4,
      title: 'Pertemuan 4',
      taskCount: 5,
      icon: Icons.layers_rounded,
      colors: [Color(0xFF0984E3), Color(0xFF74B9FF)],
      page: MenuPertemuan4Page(),
    ),
    _Pertemuan(
      number: 5,
      title: 'Pertemuan 5',
      taskCount: 4,
      icon: Icons.extension_rounded,
      colors: [Color(0xFFE17055), Color(0xFFFAB1A0)],
      page: MenuPertemuan5Page(),
    ),
    _Pertemuan(
      number: 6,
      title: 'Pertemuan 6',
      taskCount: 5,
      icon: Icons.auto_awesome_mosaic_rounded,
      colors: [Color(0xFFE84393), Color(0xFFFD79A8)],
      page: MenuPertemuan6Page(),
    ),
    _Pertemuan(
      number: 7,
      title: 'Pertemuan 7',
      taskCount: 1,
      icon: Icons.dashboard_customize_rounded,
      colors: [Color(0xFF00ACC1), Color(0xFF4DD0E1)],
      page: MenuPertemuan7Page(),
    ),
    _Pertemuan(
      number: 8,
      title: 'Pertemuan 8',
      taskCount: 1,
      icon: Icons.rocket_launch_rounded,
      colors: [Color(0xFFF39C12), Color(0xFFFDCB6E)],
      page: MenuPertemuan8Page(),
    ),
    _Pertemuan(
      number: 9,
      title: 'Pertemuan 9',
      taskCount: 1,
      icon: Icons.hub_rounded,
      colors: [Color(0xFF3F51B5), Color(0xFF7986CB)],
      page: MenuPertemuan9Page(),
    ),
    _Pertemuan(
      number: 10,
      title: 'Pertemuan 10',
      taskCount: 1,
      icon: Icons.auto_awesome_rounded,
      colors: [Color(0xFF16A34A), Color(0xFF4ADE80)],
      page: MenuPertemuan10Page(),
    ),
    _Pertemuan(
      number: 11,
      title: 'Pertemuan 11',
      taskCount: 1,
      icon: Icons.explore_rounded,
      colors: [Color(0xFF0F172A), Color(0xFF334155)],
      page: MenuPertemuan11Page(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final totalTugas = _items.fold<int>(0, (sum, e) => sum + e.taskCount);

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              _Header(
                totalPertemuan: _items.length,
                totalTugas: totalTugas,
                terbaru: _items.last.number,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Daftar Pertemuan',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_items.length} item',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
     
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, i) => _PertemuanCard(item: _items[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.totalPertemuan,
    required this.totalTugas,
    required this.terbaru,
  });

  final int totalPertemuan;
  final int totalTugas;
  final int terbaru;

  static const _hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String get _tanggal {
    final now = DateTime.now();
    return '${_hari[now.weekday - 1]}, ${now.day} ${_bulan[now.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5B4BDB), AppColors.primary, AppColors.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(top: -40, right: -30, child: _Bubble(size: 140)),
            const Positioned(bottom: -50, left: -20, child: _Bubble(size: 110)),
            const Positioned(top: 30, right: 90, child: _Bubble(size: 18)),
            Padding(
              padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopRow(),
                  const SizedBox(height: 16),
                  _buildStatsBar(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRow() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Image.asset(
                AppColors.logoPath,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.flutter_dash,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, selamat belajar 👋',
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 11.5,
                ),
              ),
              Text(
                'Mobile & Web Service',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                color: Colors.white,
                size: 12,
              ),
              const SizedBox(width: 6),
              Text(
                _tanggal,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsBar() {
    final divider = Container(
      width: 1,
      height: 28,
      color: Colors.white.withValues(alpha: 0.25),
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              icon: Icons.folder_rounded,
              value: '$totalPertemuan',
              label: 'Pertemuan',
            ),
          ),
          divider,
          Expanded(
            child: _StatItem(
              icon: Icons.task_alt_rounded,
              value: '$totalTugas',
              label: 'Tugas',
            ),
          ),
          divider,
          Expanded(
            child: _StatItem(
              icon: Icons.bolt_rounded,
              value: 'P$terbaru',
              label: 'Terbaru',
            ),
          ),
        ],
      ),
    );
  }
}


class _Bubble extends StatelessWidget {
  const _Bubble({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 14),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PertemuanCard extends StatelessWidget {
  const _PertemuanCard({required this.item});

  final _Pertemuan item;

  @override
  Widget build(BuildContext context) {
    final accent = item.colors.first;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => item.page)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: item.colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(item.icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${item.taskCount} tugas',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
