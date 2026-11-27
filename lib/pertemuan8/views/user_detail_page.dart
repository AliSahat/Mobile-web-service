import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../model/user_model.dart';
import '../services/user_service.dart';

const _accent = Color(0xFFF39C12);
const _background = Color(0xFFF7F7FB);
const _textDark = Color(0xFF1E1E2D);
const _textMuted = Color(0xFF8A8AA0);

class UserDetailPage extends StatefulWidget {
  final int userId;

  const UserDetailPage({super.key, required this.userId});

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> {
  UserModel? userDetail;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getDetailUser();
  }

  Future<void> getDetailUser() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await UserService.fetchUserDetail(widget.userId);
      if (!mounted) return;
      setState(() {
        userDetail = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _textDark,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Detail User',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: _accent),
              )
            : userDetail == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_off_outlined,
                            size: 44,
                            color: _textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Data user tidak ditemukan',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: _textMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: getDetailUser,
                            style: TextButton.styleFrom(
                              foregroundColor: _accent,
                            ),
                            child: Text(
                              'Coba Lagi',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 32,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.05),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _accent.withValues(alpha: 0.25),
                                    width: 3,
                                  ),
                                ),
                                child: Hero(
                                  tag: 'user-avatar-${userDetail!.id}',
                                  child: ClipOval(
                                    child: Image.network(
                                      userDetail!.avatar ?? '-',
                                      width: 108,
                                      height: 108,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 108,
                                        height: 108,
                                        color: _accent.withValues(alpha: 0.12),
                                        child: const Icon(
                                          Icons.person_rounded,
                                          color: _accent,
                                          size: 48,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'ID #${userDetail!.id ?? 0}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: _accent,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${userDetail!.firstName ?? '-'} ${userDetail!.lastName ?? ''}'
                                    .trim(),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: _textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userDetail!.email ?? '-',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  color: _textMuted,
                                ),
                              ),
                              const Divider(height: 32),
                              _InfoRow(
                                label: 'Nama Depan',
                                value: userDetail!.firstName ?? '-',
                              ),
                              const SizedBox(height: 12),
                              _InfoRow(
                                label: 'Nama Belakang',
                                value: userDetail!.lastName ?? '-',
                              ),
                              const SizedBox(height: 12),
                              _InfoRow(
                                label: 'Email',
                                value: userDetail!.email ?? '-',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: _textMuted,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: _textDark,
            ),
          ),
        ),
      ],
    );
  }
}
