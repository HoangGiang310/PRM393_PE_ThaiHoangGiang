import 'package:flutter/material.dart';

/// Maps a stored icon key (e.g. "restaurant") to a concrete IconData.
/// Keeping this centralized means the DB only stores a short string.
IconData categoryIconFor(String key) {
  switch (key) {
    case 'restaurant':
      return Icons.restaurant;
    case 'shopping_bag':
      return Icons.shopping_bag;
    case 'directions_car':
      return Icons.directions_car;
    case 'home':
      return Icons.home;
    case 'local_hospital':
      return Icons.local_hospital;
    case 'school':
      return Icons.school;
    case 'flight':
      return Icons.flight;
    case 'movie':
      return Icons.movie;
    case 'sports_soccer':
      return Icons.sports_soccer;
    default:
      return Icons.category;
  }
}
