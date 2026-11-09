import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_palette.dart';

class NetflixLogo extends StatelessWidget {
  const NetflixLogo({super.key, required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppPalette.netflixRed,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'N',
            style: GoogleFonts.bebasNeue(
              color: Colors.white,
              fontSize: fontSize,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'NETFLIX',
          style: GoogleFonts.bebasNeue(
            color: AppPalette.netflixRed,
            fontSize: fontSize,
            letterSpacing: 2.0,
            height: 1.0,
          ),
        ),
      ],
    );
  }
}
