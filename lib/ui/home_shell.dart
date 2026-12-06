import 'package:flutter/material.dart';

import '../update/update_ui.dart';
import 'categories_screen.dart';
import 'dashboard_screen.dart';
import 'expense_form_screen.dart';
import 'expenses_screen.dart';
import 'scan_flow.dart';
import 'settings_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/curved_sheet_scaffold.dart';
import 'widgets/floating_bottom_nav.dart';
import 'widgets/scanner_graphic.dart';

enum _AddExpenseAction { camera, gallery, manual }

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      recoverLostScan(context);
      await askUpdateConsentOnStart(context);
      if (!mounted) return;
      checkForUpdatesOnStart(context);
    });
  }

  /// Menunggu pilihan dari `_AddExpenseChoiceScreen` lalu mengeksekusi kamera/galeri/manual
  /// menggunakan `context` milik `HomeShell` yang tetap aktif (mencegah bug kembali ke beranda
  /// setelah tekan OK pada kamera).
  Future<void> _openAddPage() async {
    final choice = await Navigator.push<_AddExpenseAction>(
      context,
      MaterialPageRoute(builder: (_) => const _AddExpenseChoiceScreen()),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _AddExpenseAction.camera:
        await startScan(context, fromCamera: true);
      case _AddExpenseAction.gallery:
        await startScan(context, fromCamera: false);
      case _AddExpenseAction.manual:
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExpenseFormScreen()),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.canvasDark,
      body: IndexedStack(
        index: _tab,
        children: [
          DashboardScreen(
            onSeeAll: () => setState(() => _tab = 2),
            onSeeCategories: () => setState(() => _tab = 1),
          ),
          const CategoriesScreen(),
          const ExpensesScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: FloatingBottomNav(
        currentIndex: _tab,
        onSelectTab: (i) => setState(() => _tab = i),
        onTapAdd: _openAddPage,
      ),
    );
  }
}

/// Layar `ADD ITEM TO EXPENSES` identik dengan Row 3 Col 4 pada referensi UI Kit:
/// 2 kartu putih besar bertumpuk (SCAN STRUK & CATAT MANUAL) + tombol bulat `×`.
class _AddExpenseChoiceScreen extends StatelessWidget {
  const _AddExpenseChoiceScreen();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return CurvedSheetScaffold(
      title: 'Tambah Pengeluaran',
      uppercaseTitle: true,
      bottomClearance: 12,
      overlappingBottom: Center(
        child: CircleCloseButton(onTap: () => Navigator.pop(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 34),
        child: Column(
          children: [
            Expanded(
              child: _BigChoiceTile(
                onTap: () => Navigator.pop(context, _AddExpenseAction.camera),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const BarcodeScannerGraphic(width: 112, height: 76, laserPosition: 0.48),
                        const SizedBox(height: 14),
                        Text(
                          'SCAN STRUK',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Foto struk, bukti transfer, atau YouBike',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () => Navigator.pop(context, _AddExpenseAction.gallery),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primaryCoral,
                            backgroundColor: AppColors.primaryCoral.withValues(alpha: 0.10),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.photo_library_outlined, size: 16),
                          label: const Text(
                            'Pilih dari Galeri',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: _BigChoiceTile(
                onTap: () => Navigator.pop(context, _AddExpenseAction.manual),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark ? Colors.white54 : AppColors.canvasDark,
                              width: 2.0,
                            ),
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            size: 30,
                            color: isDark ? Colors.white : AppColors.canvasDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'CATAT MANUAL',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Isi nominal dan kategori sendiri',
                          style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BigChoiceTile extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _BigChoiceTile({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B3140) : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFF0F1F5)),
        boxShadow: AppTheme.subtleTileShadow(isDark: isDark),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}
