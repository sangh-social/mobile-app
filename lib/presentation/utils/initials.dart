import 'package:flutter/widgets.dart';

/// The first letters of the first two words, or `?` for an empty name.
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  // `characters` keeps a letter and its accents together.
  return words.take(2).map((w) => w.characters.first.toUpperCase()).join();
}
