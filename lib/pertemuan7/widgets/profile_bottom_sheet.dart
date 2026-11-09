import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_palette.dart';

class ProfileBottomSheet extends StatelessWidget {
  const ProfileBottomSheet({
    super.key,
    required this.palette,
    required this.userName,
    required this.userEmail,
    required this.favoriteCount,
    required this.onToggleTheme,
    required this.onLogout,
  });

  final AppPalette palette;
  final String userName;
  final String userEmail;
  final int favoriteCount;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 600),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: AppPalette.netflixRed,
            child: Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            userName,
            style: GoogleFonts.poppins(
              color: palette.textPrimary,
              fontSize: 18,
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
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppPalette.netflixRed.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Member Premium Ultra HD 4K • $favoriteCount Favorit',
              style: GoogleFonts.poppins(
                color: AppPalette.netflixRed,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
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
              onChanged: (_) {
                Navigator.of(context).pop();
                onToggleTheme();
              },
            ),
            onTap: () {
              Navigator.of(context).pop();
              onToggleTheme();
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onLogout();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppPalette.netflixRed,
                side: const BorderSide(color: AppPalette.netflixRed),
                padding: const EdgeInsets.symmetric(vertical: 13),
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

class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({
    super.key,
    required this.palette,
    required this.userName,
    required this.userEmail,
    required this.favoriteCount,
  });

  final AppPalette palette;
  final String userName;
  final String userEmail;
  final int favoriteCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppPalette.netflixRed, AppPalette.netflixRedDark],
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $userName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  '$userEmail • $favoriteCount Daftar Saya',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
