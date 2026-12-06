import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app_services.dart';
import '../data/backup.dart';
import '../data/database.dart';
import '../data/demo_data.dart';
import '../screens/ocr_screen.dart';
import '../security/lock_screens.dart';
import '../update/update_ui.dart';
import 'format.dart';
import 'l10n.dart';
import 'licenses.dart';
import 'theme/app_theme.dart';
import 'widgets/curved_sheet_scaffold.dart';

/// Layar Pengaturan dalam balutan `CurvedSheetScaffold` yang memanjang proporsional
/// mendekati FloatingBottomNav, dilengkapi kartu unduh/hapus Model AI Qwen2.5 di bagian atas.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _lang = 'zh_tw';
  bool _biometricAvailable = false;
  bool _exporting = false;
  bool _importing = false;
  bool? _checkUpdates;
  String? _version;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ok = await AppServices.of(context).lock.biometricAvailable();
      if (mounted) setState(() => _biometricAvailable = ok);
    });
  }

  Future<void> _import() async {
    final services = AppServices.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final picked = await services.lock.whileAway(() => FilePicker.pickFile(dialogTitle: l.chooseBackup));
    if (picked == null || !mounted) return;
    setState(() => _importing = true);
    BackupPreview? backup;
    File? copy;
    try {
      final tmp = (await getTemporaryDirectory()).path;
      copy = File(p.join(tmp, 'import-${DateTime.now().millisecondsSinceEpoch}.zip'));
      final sink = copy.openWrite();
      await sink.addStream(picked.readAsByteStream());
      await sink.close();
      backup = await openBackup(copy, tmpDir: tmp, currentSchema: services.db.schemaVersion);
      final current = (await services.db.select(services.db.expenses).get()).length;
      if (!mounted) return;
      final b = backup;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          icon: const Icon(Icons.settings_backup_restore),
          title: Text(l.restoreTitle),
          content: Text(
            '${b.createdAt == null ? l.restoreSummary(b.expenses, b.photos) : l.restoreSummaryDated(b.createdAt!, b.expenses, b.photos)}'
            '\n\n${l.restoreReplaceWarning(current)}',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.replace)),
          ],
        ),
      );
      if (ok != true) return;
      final receipts = (await services.photos.directory()).path;
      await restore(services.db, b, receiptsDir: receipts, key: await services.lock.dataKey);
      services.appearance.value = await AppearanceSettings.load(services.db);
      await services.appearance.value.cache();
      await services.art.reload();
      await _loadSettings(services);
      messenger.showSnackBar(SnackBar(content: Text(l.restoreDone(b.expenses))));
    } on BackupException catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(backupErrorText(e, l, file: picked.name)),
        duration: const Duration(seconds: 12),
        showCloseIcon: true,
      ));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal memulihkan backup. Coba lagi nanti.')));
    } finally {
      await backup?.dispose();
      if (copy != null && await copy.exists()) await copy.delete();
      try {
        await FilePicker.clearTemporaryFiles();
      } catch (_) {}
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _export() async {
    final services = AppServices.of(context);
    final l = context.l10n;
    final ok = await askPassword(context, services.lock,
        title: l.exportPasswordTitle, message: l.exportPasswordMessage, confirm: l.exportAction);
    if (!ok || !mounted) return;
    setState(() => _exporting = true);
    try {
      final file = await exportBackup(services.db, await services.lock.dataKey);
      await services.lock.whileAway(() => SharePlus.instance.share(ShareParams(
            files: [XFile(file.path, mimeType: 'application/zip')],
            title: l.exportShareTitle,
          )));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuat backup. Coba lagi nanti.')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _changePassword() async {
    final lock = AppServices.of(context).lock;
    final l = context.l10n;
    final current = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    String? error;
    var currentAlphanumeric = false;
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialog) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            title: Text(l.changePassword, style: const TextStyle(fontWeight: FontWeight.w800)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: current,
                  obscureText: true,
                  autofocus: true,
                  keyboardType: currentAlphanumeric ? TextInputType.visiblePassword : TextInputType.number,
                  inputFormatters: currentAlphanumeric ? null : [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l.currentPassword,
                    suffixIcon: IconButton(
                      tooltip: currentAlphanumeric ? 'PIN Angka' : 'Sandi Huruf',
                      icon: Icon(currentAlphanumeric ? Icons.dialpad_rounded : Icons.abc_rounded, size: 20),
                      onPressed: () => setDialog(() => currentAlphanumeric = !currentAlphanumeric),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: next,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.newPassword),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirm,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.repeatNewPassword),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
                ],
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
              FilledButton(
                onPressed: () async {
                  String? e;
                  if (next.text.length < 4) {
                    e = l.newPasswordTooShort;
                  } else if (next.text != confirm.text) {
                    e = l.newPasswordsMismatch;
                  } else if (!await lock.checkPassword(current.text)) {
                    e = l.currentPasswordWrong;
                  }
                  if (e != null) return setDialog(() => error = e);
                  await lock.setPassword(next.text);
                  if (ctx.mounted) Navigator.pop(ctx, true);
                },
                child: Text(l.save),
              ),
            ],
          ),
        ),
      );
      if (ok == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.passwordChanged)));
      }
    } finally {
      current.dispose();
      next.dispose();
      confirm.dispose();
    }
  }

  bool _settingsLoadedOnce = false;

  Future<void> _loadSettings(AppServices services) async {
    services.db.setting('receipt_lang').then((v) {
      if (mounted && v != null) setState(() => _lang = v);
    });
    updateCheckEnabled(services.db).then((v) {
      if (mounted) setState(() => _checkUpdates = v);
    });
    services.updater.currentVersion().then((v) {
      if (mounted) setState(() => _version = v);
    }, onError: (_) {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_settingsLoadedOnce) return;
    _settingsLoadedOnce = true;
    _loadSettings(AppServices.of(context));
  }

  Future<void> _checkNow() async {
    setState(() => _checking = true);
    try {
      await checkForUpdatesNow(context);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _editAccount(Account? account) async {
    final db = AppServices.of(context).db;
    final l = context.l10n;
    final activeAccounts = await db.watchAccounts().first;
    if (!mounted) return;
    final canArchive = account != null && activeAccounts.length > 1;
    final shown = account == null ? '' : accountLabel(account, l);
    final name = TextEditingController(text: shown);
    var kind = account?.kind ?? AccountKind.other;
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialog) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            title: Text(account == null ? l.newAccount : l.editAccount,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l.name, hintText: l.accountNameHint),
                ),
                const SizedBox(height: 16),
                SegmentedButton<AccountKind>(
                  segments: [
                    ButtonSegment(value: AccountKind.card, label: Text(l.accountCard)),
                    ButtonSegment(value: AccountKind.cash, label: Text(l.accountCash)),
                    ButtonSegment(value: AccountKind.other, label: Text(l.accountOther)),
                  ],
                  selected: {kind},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setDialog(() => kind = s.first),
                ),
              ],
            ),
            actions: [
              if (canArchive)
                TextButton(
                  onPressed: () async {
                    await db.saveAccount(AccountsCompanion(id: Value(account.id), archived: const Value(true)));
                    if (ctx.mounted) Navigator.pop(ctx, false);
                  },
                  child: Text(l.archive),
                ),
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
            ],
          ),
        ),
      );
      if (ok == true && name.text.trim().isNotEmpty) {
        final newName = account != null && name.text.trim() == shown ? account.name : name.text.trim();
        await db.saveAccount(AccountsCompanion(
          id: account == null ? const Value.absent() : Value(account.id),
          name: Value(newName),
          kind: Value(kind),
        ));
      }
    } finally {
      name.dispose();
    }
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: AppColors.primaryCoral,
          ),
        ),
      );

  Widget _pastelIcon(IconData icon, int paletteIndex) {
    final p = categoryPastelPalette[paletteIndex % categoryPastelPalette.length];
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: p.bg, shape: BoxShape.circle),
      child: Icon(icon, color: p.fg, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = AppServices.of(context).db;
    final l = context.l10n;

    return CurvedSheetScaffold(
      title: l.settings,
      subtitle: 'HaiBill',
      headerTopPadding: 20,
      headerBottomPadding: 18,
      bottomClearance: 10,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        children: [
          _sectionLabel('AI Pembaca Struk'),
          const _AiModelSettingsCard(),
          const Divider(indent: 18, endIndent: 18),
          _sectionLabel(l.sectionAppearance),
          const _AppearancePicker(),
          const Divider(indent: 18, endIndent: 18),
          _sectionLabel(l.sectionSecurity),
          ListTile(
            leading: _pastelIcon(Icons.pin_rounded, 0),
            title: Text(l.changePassword, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: _changePassword,
          ),
          ListenableBuilder(
            listenable: AppServices.of(context).lock,
            builder: (context, _) {
              final lock = AppServices.of(context).lock;
              return SwitchListTile(
                secondary: _pastelIcon(Icons.fingerprint_rounded, 3),
                title: Text(l.biometricUnlock, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(
                  _biometricAvailable ? l.biometricKeepsPassword : l.biometricNone,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                value: lock.biometricEnabled,
                onChanged: _biometricAvailable || lock.biometricEnabled
                    ? (v) => lock.setBiometric(v, reason: l.biometricPromptConfirm, cancel: l.biometricUsePassword)
                    : null,
              );
            },
          ),
          const Divider(indent: 18, endIndent: 18),
          _sectionLabel(l.sectionReceipts),
          ListTile(
            leading: _pastelIcon(Icons.translate_rounded, 2),
            title: Text(l.receiptLanguage, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text(l.receiptLanguageHint, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: SegmentedButton<String>(
              segments: [
                const ButtonSegment(value: 'zh_tw', label: Text('Taiwan', maxLines: 1, softWrap: false)),
                const ButtonSegment(value: 'id', label: Text('Indonesia', maxLines: 1, softWrap: false)),
                ButtonSegment(value: 'en', label: Text(l.receiptLangEnglish, maxLines: 1, softWrap: false)),
              ],
              selected: {const {'zh_tw', 'id', 'en'}.contains(_lang) ? _lang : 'zh_tw'},
              showSelectedIcon: false,
              onSelectionChanged: (s) {
                setState(() => _lang = s.first);
                db.setSetting('receipt_lang', s.first);
              },
            ),
          ),
          ListTile(
            leading: _pastelIcon(Icons.document_scanner_rounded, 1),
            title: Text(l.tryReader, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text(l.tryReaderHint, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OcrScreen())),
          ),
          const Divider(indent: 18, endIndent: 18),
          _sectionLabel(l.sectionAccounts),
          StreamBuilder<List<Account>>(
            stream: db.watchAccounts(),
            builder: (context, snap) => Column(
              children: [
                for (final a in snap.data ?? const <Account>[])
                  ListTile(
                    leading: _pastelIcon(accountIcon(a.kind), 5),
                    title: Text(accountLabel(a, l), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
                    onTap: () => _editAccount(a),
                  ),
                ListTile(
                  leading: _pastelIcon(Icons.add_rounded, 4),
                  title: Text(l.addAccount, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  onTap: () => _editAccount(null),
                ),
              ],
            ),
          ),
          const Divider(indent: 18, endIndent: 18),
          _sectionLabel(l.sectionData),
          ListTile(
            leading: _pastelIcon(Icons.shield_outlined, 4),
            title: Text(l.dataStaysOnPhone, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text(l.dataStaysOnPhoneHint, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ),
          ListTile(
            leading: _exporting
                ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : _pastelIcon(Icons.ios_share_rounded, 5),
            title: Text(l.exportData, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text(l.exportDataHint, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            enabled: !_exporting,
            onTap: _export,
          ),
          ListTile(
            leading: _importing
                ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : _pastelIcon(Icons.settings_backup_restore_rounded, 0),
            title: Text(l.importBackup, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text(l.importBackupHint, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            enabled: !_importing,
            onTap: _import,
          ),
          const Divider(indent: 18, endIndent: 18),
          _sectionLabel(l.sectionUpdates),
          SwitchListTile(
            secondary: _pastelIcon(Icons.system_update_outlined, 2),
            title: Text(l.updateCheckOnStart, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text(l.updateCheckOnStartHint, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            value: _checkUpdates ?? false,
            onChanged: _checkUpdates == null
                ? null
                : (v) {
                    setState(() => _checkUpdates = v);
                    setUpdateCheckEnabled(db, v);
                  },
          ),
          ListTile(
            leading: _checking
                ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : _pastelIcon(Icons.refresh_rounded, 1),
            title: Text(l.updateCheckNow, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: _version == null
                ? null
                : Text(l.updateInstalledVersion(_version!), style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            enabled: !_checking,
            onTap: _checkNow,
          ),
          ListTile(
            leading: _pastelIcon(Icons.gavel_rounded, 3),
            title: Text(l.licenseTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text(
              l.licenseNotice(receiptCopyright),
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            onTap: () => showReceiptLicenses(context, _version),
          ),
          if (demoEnabled)
            ListTile(
              leading: _pastelIcon(Icons.science_outlined, 4),
              title: Text(l.loadDemo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              subtitle: Text(l.loadDemoHint, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              onTap: () async {
                final month = AppServices.of(context).month;
                await loadDemoData(db, DateTime(2026, 10));
                await loadDemoIsland(db);
                month.value = DateTime(2026, 10);
              },
            ),
        ],
      ),
    );
  }
}

/// Kartu pengaturan unduh & hapus model AI Qwen2.5-0.5B-Instruct (ONNX INT4).
class _AiModelSettingsCard extends StatelessWidget {
  const _AiModelSettingsCard();

  @override
  Widget build(BuildContext context) {
    final manager = AppServices.of(context).aiModelManager;
    final extractor = AppServices.of(context).smartExtractor;
    if (manager == null) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final p = categoryPastelPalette[0];

    return ListenableBuilder(
      listenable: manager,
      builder: (context, _) {
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2B3140) : AppColors.tileSoft,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFECEEF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: p.bg, shape: BoxShape.circle),
                    child: Icon(Icons.auto_awesome_rounded, color: p.fg, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Flexible(
                              child: Text(
                                'Qwen2.5-0.5B Kontekstual',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: (manager.isReady ? AppColors.budgetSafeGreen : AppColors.primaryCoral)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                manager.isReady ? 'Aktif' : manager.modelSizeLabel,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: manager.isReady ? AppColors.budgetSafeGreen : AppColors.primaryCoral,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          manager.isDownloading
                              ? 'Mengunduh model... ${manager.downloadProgressLabel}'
                              : manager.isReady
                                  ? 'Aktif (${manager.modelSizeLabel}) · Siap dipakai offline'
                                  : (manager.errorMessage ??
                                      'Bantu baca struk, bukti transfer, dan YouBike secara offline'),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: manager.errorMessage != null ? AppColors.budgetOverRed : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (manager.isDownloading) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: manager.progress > 0 ? manager.progress : null,
                    minHeight: 6,
                    backgroundColor: AppColors.barInactive,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primaryCoral),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: manager.cancelDownload,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.budgetOverRed,
                    side: const BorderSide(color: AppColors.budgetOverRed),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 17),
                  label: const Text('Batalkan Unduhan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                ),
              ] else if (manager.isReady) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                        title: const Text('Hapus Model AI?', style: TextStyle(fontWeight: FontWeight.w800)),
                        content: Text(
                          'Model Qwen2.5 (${manager.modelSizeLabel}) akan dihapus dari penyimpanan HP. Kamu bisa mengunduhnya lagi kapan saja.',
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                          FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: AppColors.budgetOverRed),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Hapus Model'),
                          ),
                        ],
                      ),
                    );
                    if (confirm != true) return;
                    await extractor?.dispose();
                    await manager.deleteCache();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.budgetOverRed,
                    side: BorderSide(color: AppColors.budgetOverRed.withValues(alpha: 0.5)),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 17),
                  label: Text(
                    'Hapus Model AI (${manager.modelSizeLabel})',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: manager.downloadModel,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    'Unduh Model AI (${manager.modelSizeLabel})',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AppearancePicker extends StatelessWidget {
  const _AppearancePicker();

  @override
  Widget build(BuildContext context) {
    final services = AppServices.of(context);
    final l = context.l10n;
    return ValueListenableBuilder(
      valueListenable: services.appearance,
      builder: (context, appearance, _) {
        void update(AppearanceSettings next) {
          services.appearance.value = next;
          next.save(services.db);
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode_outlined, size: 18),
                    label: Text(l.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode_outlined, size: 18),
                    label: Text(l.themeDark),
                  ),
                ],
                selected: {appearance.mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light},
                showSelectedIcon: false,
                onSelectionChanged: (s) => update(appearance.copyWith(mode: s.first)),
              ),
              const SizedBox(height: 14),
              Text(l.appLanguage, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'zh', label: Text('Taiwan', maxLines: 1, softWrap: false)),
                  ButtonSegment(value: 'id', label: Text('Indonesia', maxLines: 1, softWrap: false)),
                  ButtonSegment(value: 'en', label: Text('English', maxLines: 1, softWrap: false)),
                ],
                selected: {appLanguages.contains(appearance.language) ? appearance.language : 'id'},
                showSelectedIcon: false,
                onSelectionChanged: (s) => update(appearance.copyWith(language: s.first)),
              ),
            ],
          ),
        );
      },
    );
  }
}
