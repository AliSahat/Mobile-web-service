import 'package:flutter/material.dart';

class MovieItem {
  const MovieItem({
    required this.id,
    required this.title,
    required this.genre,
    required this.year,
    required this.duration,
    required this.rating,
    required this.ageRating,
    required this.matchPercent,
    required this.synopsis,
    required this.director,
    required this.cast,
    required this.imageUrl,
    required this.posterColors,
    required this.posterIcon,
    this.isTrending = false,
    this.isOriginal = true,
  });

  final String id;
  final String title;
  final String genre;
  final String year;
  final String duration;
  final double rating;
  final String ageRating;
  final int matchPercent;
  final String synopsis;
  final String director;
  final String cast;
  final String imageUrl;
  final List<Color> posterColors;
  final IconData posterIcon;
  final bool isTrending;
  final bool isOriginal;
}
