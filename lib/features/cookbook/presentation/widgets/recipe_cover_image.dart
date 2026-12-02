import '../../../../core/theme/crave_colors.dart';
import 'dart:io';

import 'package:flutter/material.dart';

/// A recipe's cover photo filling its box, or the plate icon when the recipe
/// has no photo or the file cannot be read.
class RecipeCoverImage extends StatelessWidget {
  const RecipeCoverImage({
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.iconSize = 56,
    super.key,
  });

  final String? imagePath;
  final BoxFit fit;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: Icon(
        Icons.restaurant,
        size: iconSize,
        color: context.colors.primary,
      ),
    );
    final path = imagePath;
    if (path == null) return placeholder;
    return Image.file(
      File(path),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
