import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../format.dart';
import '../theme/app_theme.dart';

/// Badge lingkaran pastel lembut untuk ikon kategori.
class PastelCategoryBadge extends StatelessWidget {
  final Category category;
  final double size;

  const PastelCategoryBadge({
    super.key,
    required this.category,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    final pastel = pastelForCategory(category);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? pastel.fg.withValues(alpha: 0.22) : pastel.bg,
        shape: BoxShape.circle,
      ),
      child: Icon(
        iconOf(category),
        size: size * 0.48,
        color: pastel.fg,
      ),
    );
  }
}
