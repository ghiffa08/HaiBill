import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Scaffold khas UI Kit dengan split-backdrop (Warm Beige `#EAE4DF` di bagian atas,
/// Dark Slate `#464E5E` di bawah) serta kartu putih melayang bersudut 34px di
/// keempat sisinya yang memanjang proporsional hingga tepat di atas navigasi bawah.
class CurvedSheetScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool uppercaseTitle;
  final bool darkCanvas;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? headerExtra;
  final Widget child;
  final Widget? overlappingBottom;
  final Widget? bottomBar;
  final VoidCallback? onClose;
  final VoidCallback? onBack;
  final double bottomClearance;
  final double headerTopPadding;
  final double headerBottomPadding;

  const CurvedSheetScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.uppercaseTitle = false,
    this.darkCanvas = false,
    this.leading,
    this.actions = const [],
    this.headerExtra,
    required this.child,
    this.overlappingBottom,
    this.bottomBar,
    this.onClose,
    this.onBack,
    this.bottomClearance = 10,
    this.headerTopPadding = 18,
    this.headerBottomPadding = 18,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final topColor = darkCanvas
        ? AppColors.canvasDark
        : (isDarkTheme ? AppColors.canvasBeigeDark : AppColors.canvasBeige);
    final bottomColor = isDarkTheme ? const Color(0xFF171A23) : AppColors.canvasDark;
    final titleColor = darkCanvas ? Colors.white : (isDarkTheme ? Colors.white : AppColors.textPrimary);
    final subtitleColor = darkCanvas ? Colors.white70 : AppColors.textMuted;
    final cardColor = isDarkTheme ? AppColors.surfaceCardDark : AppColors.surfaceCard;

    return Scaffold(
      backgroundColor: bottomColor,
      body: Stack(
        children: [
          // Split Backdrop: Beige hangat di bagian atas (~38%), Dark Slate di bagian bawah (~62%)
          Positioned.fill(
            child: Column(
              children: [
                Expanded(flex: 38, child: ColoredBox(color: topColor, child: const SizedBox.expand())),
                Expanded(flex: 62, child: ColoredBox(color: bottomColor, child: const SizedBox.expand())),
              ],
            ),
          ),
          SafeArea(
            bottom: bottomBar == null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(18, headerTopPadding, 18, headerBottomPadding),
                  child: SizedBox(
                    height: subtitle != null && subtitle!.isNotEmpty ? 52 : 38,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: leading ??
                              (onBack != null
                                  ? IconButton(
                                      onPressed: onBack,
                                      visualDensity: VisualDensity.compact,
                                      icon: Icon(Icons.arrow_back_rounded, color: titleColor, size: 22),
                                    )
                                  : (onClose != null
                                      ? IconButton(
                                          onPressed: onClose,
                                          visualDensity: VisualDensity.compact,
                                          icon: Icon(Icons.close_rounded, color: titleColor, size: 22),
                                        )
                                      : const SizedBox(width: 40))),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 52),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                uppercaseTitle ? title.toUpperCase() : title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: uppercaseTitle ? 13 : 21,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: uppercaseTitle ? 1.1 : -0.3,
                                  color: titleColor,
                                ),
                              ),
                              if (subtitle != null && subtitle!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: subtitleColor),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (actions.isNotEmpty)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Row(mainAxisSize: MainAxisSize.min, children: actions),
                          ),
                      ],
                    ),
                  ),
                ),
                if (headerExtra != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                    child: headerExtra!,
                  ),
                // Kartu putih utama memanjang proporsional mendekati floating bottom bar
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 40;
                      final showOverlap = overlappingBottom != null && !keyboardOpen;
                      return Padding(
                        padding: EdgeInsets.fromLTRB(14, 0, 14, keyboardOpen ? 6 : bottomClearance),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              bottom: showOverlap ? 22 : 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                                  boxShadow: AppTheme.softCardShadow(isDark: isDarkTheme),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: child,
                              ),
                            ),
                            if (showOverlap)
                              Positioned(
                                left: 18,
                                right: 18,
                                bottom: 0,
                                child: overlappingBottom!,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Tombol bulat putih berbayang lembut (`×`) di bibir bawah kartu modal UI Kit.
class CircleCloseButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final Color iconColor;

  const CircleCloseButton({
    super.key,
    required this.onTap,
    this.icon = Icons.close_rounded,
    this.iconColor = AppColors.primaryCoral,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.surfaceCardDark : Colors.white,
      shape: const CircleBorder(),
      elevation: 6,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}
