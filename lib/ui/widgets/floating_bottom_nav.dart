import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Bottom navigation bar kapsul putih penuh (`Stadium`) yang mengapung di atas
/// latar Dark Slate `#464E5E`, dengan tombol aksi utama (`+`) tepat di tengah.
class FloatingBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onTapAdd;

  const FloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onTapAdd,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? AppColors.surfaceCardDark : Colors.white;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            color: barBg,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.38 : 0.16),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _CapsuleNavIcon(
                icon: currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
                tooltip: 'Beranda',
                selected: currentIndex == 0,
                onTap: () => onSelectTab(0),
              ),
              _CapsuleNavIcon(
                icon: currentIndex == 1 ? Icons.emoji_events_rounded : Icons.emoji_events_outlined,
                tooltip: 'Kategori',
                selected: currentIndex == 1,
                onTap: () => onSelectTab(1),
              ),
              // Tombol aksi utama (+ / Scan Struk) menonjol tepat di tengah
              Tooltip(
                message: 'Tambah',
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primaryCoral,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryCoral.withValues(alpha: 0.42),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onTapAdd,
                      customBorder: const CircleBorder(),
                      child: const Icon(Icons.add_rounded, color: Colors.white, size: 27),
                    ),
                  ),
                ),
              ),
              _CapsuleNavIcon(
                icon: currentIndex == 2 ? Icons.pie_chart_rounded : Icons.pie_chart_outline_rounded,
                tooltip: 'Riwayat',
                selected: currentIndex == 2,
                onTap: () => onSelectTab(2),
              ),
              _CapsuleNavIcon(
                icon: currentIndex == 3 ? Icons.tune_rounded : Icons.tune_outlined,
                tooltip: 'Pengaturan',
                selected: currentIndex == 3,
                onTap: () => onSelectTab(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapsuleNavIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  const _CapsuleNavIcon({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryCoral : const Color(0xFFB5BCC9);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 5 : 0,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.primaryCoral,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
