import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/catalog_data.dart';
import '../models/movie_item.dart';
import '../theme/app_palette.dart';
import '../widgets/glass_bottom_navbar.dart';
import '../widgets/hero_featured_banner.dart';
import '../widgets/movie_detail_sheet.dart';
import '../widgets/movie_grid_card.dart';
import '../widgets/netflix_logo.dart';
import '../widgets/profile_bottom_sheet.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.palette,
    required this.userName,
    required this.userEmail,
    required this.onToggleTheme,
    required this.onLogout,
  });

  final AppPalette palette;
  final String userName;
  final String userEmail;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedGenre = 'Semua';
  int _currentTabIndex = 0;
  final Set<String> _favoriteIds = {'m1', 'm2'};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MovieItem> get _filteredMovies {
    return kCatalogMovies.where((movie) {
      // Filter berdasarkan tab aktif (Beranda / Trending / Daftar Saya)
      if (_currentTabIndex == 1 && !movie.isTrending) {
        return false;
      }
      if (_currentTabIndex == 2 && !_favoriteIds.contains(movie.id)) {
        return false;
      }

      // Filter berdasarkan chip genre (khusus tab Beranda)
      final matchesGenre = _currentTabIndex != 0
          ? true
          : switch (_selectedGenre) {
              'Semua' => true,
              'Favorit Saya' => _favoriteIds.contains(movie.id),
              _ => movie.genre.toLowerCase() == _selectedGenre.toLowerCase(),
            };

      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          movie.title.toLowerCase().contains(q) ||
          movie.genre.toLowerCase().contains(q) ||
          movie.director.toLowerCase().contains(q) ||
          movie.cast.toLowerCase().contains(q) ||
          movie.year.contains(q);

      return matchesGenre && matchesQuery;
    }).toList();
  }

  void _toggleFavorite(MovieItem movie) {
    setState(() {
      if (_favoriteIds.contains(movie.id)) {
        _favoriteIds.remove(movie.id);
      } else {
        _favoriteIds.add(movie.id);
      }
    });

    final added = _favoriteIds.contains(movie.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              added ? AppPalette.netflixRed : widget.palette.surfaceElevated,
          content: Text(
            added
                ? '${movie.title} ditambahkan ke Daftar Saya'
                : '${movie.title} dihapus dari Daftar Saya',
            style: GoogleFonts.poppins(
              color: added ? Colors.white : widget.palette.textPrimary,
              fontSize: 12.5,
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showMovieDetail(MovieItem movie) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return MovieDetailSheet(
          movie: movie,
          palette: widget.palette,
          isFavorite: _favoriteIds.contains(movie.id),
          onPlayTap: () {
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  backgroundColor: AppPalette.netflixRed,
                  behavior: SnackBarBehavior.floating,
                  content: Text(
                    'Memutar "${movie.title}" dalam kualitas 4K HDR...',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
              );
          },
          onFavoriteTap: () {
            Navigator.of(sheetContext).pop();
            _toggleFavorite(movie);
          },
        );
      },
    );
  }

  void _showProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ProfileBottomSheet(
          palette: widget.palette,
          userName: widget.userName,
          userEmail: widget.userEmail,
          favoriteCount: _favoriteIds.length,
          onToggleTheme: widget.onToggleTheme,
          onLogout: widget.onLogout,
        );
      },
    );
  }

  String get _sectionTitle {
    if (_searchQuery.trim().isNotEmpty) {
      return 'Hasil Pencarian "${_searchQuery.trim()}"';
    }
    return switch (_currentTabIndex) {
      1 => 'Trending & Populer Minggu Ini',
      2 => 'Daftar Tontonan Saya',
      _ => 'Katalog $_selectedGenre',
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final movies = _filteredMovies;
    final featuredMovie = kCatalogMovies.first;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Stack(
              children: [
                // ------------------------------------------------------------
                // MAIN SCROLLABLE CONTENT (SCROLLS BEHIND GLASS NAVBAR)
                // ------------------------------------------------------------
                CustomScrollView(
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Bar: Logo, Dark/Light Mode, Profile
                            Row(
                              children: [
                                const NetflixLogo(fontSize: 24),
                                const Spacer(),
                                Material(
                                  color: p.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(color: p.border),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: widget.onToggleTheme,
                                    child: Padding(
                                      padding: const EdgeInsets.all(9),
                                      child: Icon(
                                        p.isDark
                                            ? Icons.dark_mode_rounded
                                            : Icons.light_mode_rounded,
                                        size: 19,
                                        color: p.isDark
                                            ? AppPalette.accentGold
                                            : AppPalette.netflixRed,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: _showProfileSheet,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.surface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: p.border),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(
                                          radius: 13,
                                          backgroundColor: AppPalette.netflixRed,
                                          child: Text(
                                            widget.userName.isNotEmpty
                                                ? widget.userName[0]
                                                      .toUpperCase()
                                                : 'U',
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 90,
                                          ),
                                          child: Text(
                                            widget.userName.split(' ').first,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: p.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            if (_currentTabIndex != 3) ...[
                              const SizedBox(height: 14),
                              TextField(
                                controller: _searchController,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 13.5,
                                ),
                                onChanged: (val) {
                                  setState(() {
                                    _searchQuery = val;
                                  });
                                },
                                decoration: InputDecoration(
                                  hintText:
                                      'Cari judul film, genre, pemeran, atau tahun...',
                                  hintStyle: TextStyle(
                                    color: p.textSecondary,
                                    fontSize: 13,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: AppPalette.netflixRed,
                                  ),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? IconButton(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {
                                              _searchQuery = '';
                                            });
                                          },
                                          icon: Icon(
                                            Icons.close_rounded,
                                            color: p.textSecondary,
                                            size: 18,
                                          ),
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: p.surface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: p.border),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: p.border),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: AppPalette.netflixRed,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ProfileSummaryCard(
                                palette: p,
                                userName: widget.userName,
                                userEmail: widget.userEmail,
                                favoriteCount: _favoriteIds.length,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // TAB 3: DEDICATED PROFILE VIEW
                    if (_currentTabIndex == 3)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                          child: _ProfileTabView(
                            palette: p,
                            userName: widget.userName,
                            userEmail: widget.userEmail,
                            favoriteCount: _favoriteIds.length,
                            totalMovies: kCatalogMovies.length,
                            onToggleTheme: widget.onToggleTheme,
                            onLogout: widget.onLogout,
                          ),
                        ),
                      )
                    else ...[
                      // HERO BANNER ON HOME TAB
                      if (_currentTabIndex == 0 &&
                          _searchQuery.trim().isEmpty &&
                          _selectedGenre == 'Semua')
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                            child: HeroFeaturedBanner(
                              movie: featuredMovie,
                              isFavorite: _favoriteIds.contains(
                                featuredMovie.id,
                              ),
                              onPlayTap: () => _showMovieDetail(featuredMovie),
                              onFavoriteTap: () =>
                                  _toggleFavorite(featuredMovie),
                            ),
                          ),
                        ),

                      // GENRE FILTER CHIPS ON HOME TAB
                      if (_currentTabIndex == 0)
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 44,
                            child: ListView.separated(
                              physics: const ClampingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              scrollDirection: Axis.horizontal,
                              itemCount: kMovieGenres.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final genre = kMovieGenres[index];
                                final isSelected = genre == _selectedGenre;

                                return ChoiceChip(
                                  label: Text(genre),
                                  selected: isSelected,
                                  showCheckmark: false,
                                  selectedColor: AppPalette.netflixRed,
                                  backgroundColor: p.surface,
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppPalette.netflixRed
                                        : p.border,
                                  ),
                                  labelStyle: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : p.textPrimary,
                                  ),
                                  onSelected: (_) {
                                    setState(() {
                                      _selectedGenre = genre;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ),

                      // SECTION HEADER
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _sectionTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppPalette.netflixRed.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${movies.length} Film',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppPalette.netflixRed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // MOVIE GRID
                      if (movies.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 40,
                                horizontal: 20,
                              ),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: p.border),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    _currentTabIndex == 2
                                        ? Icons.bookmark_border_rounded
                                        : Icons.search_off_rounded,
                                    size: 48,
                                    color: AppPalette.netflixRed,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _currentTabIndex == 2
                                        ? 'Daftar Saya masih kosong'
                                        : 'Film tidak ditemukan',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _currentTabIndex == 2
                                        ? 'Ketuk ikon bookmark pada poster film untuk menyimpannya ke sini.'
                                        : 'Coba gunakan kata kunci pencarian atau kategori lain.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 115),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 0.68,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final movie = movies[index];
                                final isFav = _favoriteIds.contains(movie.id);

                                return MovieGridCard(
                                  movie: movie,
                                  palette: p,
                                  isFavorite: isFav,
                                  onTap: () => _showMovieDetail(movie),
                                  onFavoriteTap: () => _toggleFavorite(movie),
                                );
                              },
                              childCount: movies.length,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),

                // ------------------------------------------------------------
                // FLOATING GLASS BOTTOM NAVBAR
                // ------------------------------------------------------------
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GlassBottomNavbar(
                    currentIndex: _currentTabIndex,
                    palette: p,
                    favoriteCount: _favoriteIds.length,
                    onTap: (index) {
                      setState(() {
                        _currentTabIndex = index;
                      });
                    },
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

class _ProfileTabView extends StatelessWidget {
  const _ProfileTabView({
    required this.palette,
    required this.userName,
    required this.userEmail,
    required this.favoriteCount,
    required this.totalMovies,
    required this.onToggleTheme,
    required this.onLogout,
  });

  final AppPalette palette;
  final String userName;
  final String userEmail;
  final int favoriteCount;
  final int totalMovies;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: AppPalette.netflixRed,
            child: Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            userName,
            style: GoogleFonts.poppins(
              color: palette.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            userEmail,
            style: GoogleFonts.poppins(
              color: palette.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppPalette.netflixRed.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Member Premium Ultra HD 4K',
              style: GoogleFonts.poppins(
                color: AppPalette.netflixRed,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$totalMovies',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        'Total Katalog',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$favoriteCount',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.netflixRed,
                        ),
                      ),
                      Text(
                        'Daftar Saya',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: palette.border),
            ),
            tileColor: palette.surfaceElevated,
            leading: Icon(
              palette.isDark
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              color: palette.isDark
                  ? AppPalette.accentGold
                  : AppPalette.netflixRed,
            ),
            title: Text(
              palette.isDark ? 'Mode Gelap Aktif' : 'Mode Terang Aktif',
              style: GoogleFonts.poppins(
                color: palette.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              'Ketuk untuk mengganti tema tampilan',
              style: GoogleFonts.poppins(
                color: palette.textSecondary,
                fontSize: 12,
              ),
            ),
            trailing: Switch(
              value: palette.isDark,
              activeThumbColor: AppPalette.netflixRed,
              onChanged: (_) => onToggleTheme(),
            ),
            onTap: onToggleTheme,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppPalette.netflixRed,
                side: const BorderSide(color: AppPalette.netflixRed),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                'Keluar (Logout)',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
