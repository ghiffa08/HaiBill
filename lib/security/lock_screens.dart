import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ui/l10n.dart';
import '../ui/theme/app_theme.dart';
import '../ui/widgets/pill_action_button.dart';
import 'app_lock.dart';

/// Menutup aplikasi dengan layar PIN Setup / Unlock bergaya UI Kit
/// (Row 1 Col 1 `Sign in` dengan header Peach-Coral & Row 1 Col 2 `Register` dengan header Dark Slate).
class LockGate extends StatelessWidget {
  final AppLock lock;
  final Widget child;
  const LockGate({super.key, required this.lock, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: lock,
      builder: (context, _) {
        final state = lock.state;
        final cover = switch (state) {
          AppLockState.unlocked => null,
          AppLockState.loading => const Scaffold(backgroundColor: AppColors.canvasDark),
          AppLockState.needsSetup => _SetupScreen(lock),
          AppLockState.locked => _LockScreen(lock),
          AppLockState.confirmBiometric => _ConfirmBiometricScreen(lock),
        };
        return Stack(
          fit: StackFit.expand,
          children: [
            Offstage(offstage: cover != null, child: child),
            if (cover != null)
              Overlay(
                key: ValueKey(state),
                initialEntries: [OverlayEntry(builder: (_) => cover)],
              ),
          ],
        );
      },
    );
  }
}

/// Kerangka layar autentikasi identik dengan `Sign in` / `Register` di UI Kit:
/// Header berwarna penuh dengan squircle putih berikon koin/gembok di tengah,
/// diikuti sheet putih melengkung besar (`38px`) dari tengah hingga bawah layar.
class _AuthCardShell extends StatelessWidget {
  final Color headerColor;
  final IconData badgeIcon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _AuthCardShell({
    required this.headerColor,
    required this.badgeIcon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetColor = isDark ? AppColors.surfaceCardDark : Colors.white;

    return Scaffold(
      backgroundColor: headerColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Area Header + Squircle Ikon Putih
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFEBEF),
                      border: Border.all(color: const Color(0xFFFF6B8B), width: 1.8),
                    ),
                    child: Icon(badgeIcon, color: const Color(0xFFFF6B8B), size: 22),
                  ),
                ),
              ),
            ),
            // Sheet Putih Melengkung Penuh ke Bawah
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: sheetColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(38)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 24,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 34, 28, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 28),
                          ...children,
                        ],
                      ),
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

class _PinField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String? error;
  final bool autofocus;
  final TextInputAction action;
  final VoidCallback? onSubmitted;
  final bool allowAlphanumericToggle;

  const _PinField({
    required this.controller,
    this.focusNode,
    required this.label,
    this.error,
    this.autofocus = false,
    this.action = TextInputAction.done,
    this.onSubmitted,
    this.allowAlphanumericToggle = false,
  });

  @override
  State<_PinField> createState() => _PinFieldState();
}

class _PinFieldState extends State<_PinField> {
  bool _visible = false;
  bool _alphanumeric = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      obscureText: !_visible,
      keyboardType: _alphanumeric ? TextInputType.visiblePassword : TextInputType.number,
      inputFormatters: _alphanumeric ? null : [FilteringTextInputFormatter.digitsOnly],
      enableSuggestions: false,
      autocorrect: false,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: _alphanumeric ? 1.5 : 4),
      textInputAction: widget.action,
      onSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        hintText: widget.label,
        hintStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, letterSpacing: 0, color: AppColors.textMuted),
        errorText: widget.error,
        prefixIcon: widget.allowAlphanumericToggle
            ? ExcludeFocus(
                child: IconButton(
                  tooltip: _alphanumeric ? 'PIN Angka' : 'Sandi Huruf',
                  icon: Icon(
                    _alphanumeric ? Icons.dialpad_rounded : Icons.abc_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                  onPressed: () => setState(() => _alphanumeric = !_alphanumeric),
                ),
              )
            : const SizedBox(width: 44),
        suffixIcon: ExcludeFocus(
          child: IconButton(
            tooltip: _visible ? context.l10n.hidePassword : context.l10n.showPassword,
            icon: Icon(
              _visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 20,
              color: AppColors.textMuted,
            ),
            onPressed: () => setState(() => _visible = !_visible),
          ),
        ),
      ),
    );
  }
}

/// Layar pembuatan PIN pertama kali (Header Peach-Coral `#FF986A` ala `Sign in` UI Kit).
class _SetupScreen extends StatefulWidget {
  final AppLock lock;
  const _SetupScreen(this.lock);

  @override
  State<_SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<_SetupScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error, _confirmError;
  bool _busy = false;
  bool _askBiometric = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final p = _password.text;
    setState(() {
      _error = p.length < 4 ? context.l10n.passwordTooShort : null;
      _confirmError = _error == null && _confirm.text != p ? context.l10n.passwordsMismatch : null;
    });
    if (_error != null || _confirmError != null) return;
    setState(() => _busy = true);
    await widget.lock.setPassword(p, unlock: false);
    if (await widget.lock.biometricAvailable()) {
      if (mounted) {
        setState(() {
          _askBiometric = true;
          _busy = false;
        });
      }
      return;
    }
    widget.lock.enter();
  }

  Future<void> _finish({required bool biometric}) async {
    setState(() => _busy = true);
    final l = context.l10n;
    if (biometric &&
        !await widget.lock.setBiometric(true, reason: l.biometricPromptConfirm, cancel: l.biometricUsePassword)) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    widget.lock.enter();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_askBiometric) {
      return _AuthCardShell(
        headerColor: AppColors.headerPeach,
        badgeIcon: Icons.fingerprint_rounded,
        title: l.useBiometricTitle,
        subtitle: l.useBiometricMessage,
        children: [
          Center(
            child: SizedBox(
              width: 220,
              child: PillActionButton(
                label: l.useBiometric,
                icon: Icons.fingerprint_rounded,
                loading: _busy,
                onPressed: () => _finish(biometric: true),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _busy ? null : () => _finish(biometric: false),
              child: Text(l.notNow, style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      );
    }
    return _AuthCardShell(
      headerColor: AppColors.headerPeach,
      badgeIcon: Icons.attach_money_rounded,
      title: l.setupTitle,
      subtitle: l.setupMessage,
      children: [
        _PinField(
          controller: _password,
          label: l.password,
          error: _error,
          autofocus: true,
          action: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _PinField(
          controller: _confirm,
          label: l.repeatPassword,
          error: _confirmError,
          onSubmitted: _save,
        ),
        const SizedBox(height: 26),
        Center(
          child: SizedBox(
            width: 210,
            child: PillActionButton(
              label: l.continueLabel,
              loading: _busy,
              onPressed: _save,
            ),
          ),
        ),
      ],
    );
  }
}

/// Layar buka kunci PIN (Header Dark Slate `#464E5E` ala `Register` / `Forgot Password` UI Kit).
class _LockScreen extends StatefulWidget {
  final AppLock lock;
  const _LockScreen(this.lock);

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  final _password = TextEditingController();
  final _focus = FocusNode();
  String? _error;
  bool _busy = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    widget.lock.addListener(_lockChanged);
    if (widget.lock.biometricEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _biometric());
    }
  }

  void _lockChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.lock.removeListener(_lockChanged);
    _tick?.cancel();
    _password.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _biometric() {
    if (!mounted) return;
    final l = context.l10n;
    widget.lock.unlockWithBiometric(reason: l.biometricPromptUnlock, cancel: l.biometricUsePassword);
  }

  Future<void> _unlock() async {
    if (_password.text.isEmpty || _busy) return;
    setState(() => _busy = true);
    final ok = await widget.lock.unlockWithPassword(_password.text);
    if (!mounted || ok) return;
    _password.clear();
    setState(() {
      _busy = false;
      _error = context.l10n.wrongPassword;
    });
    _focus.requestFocus();
    if (widget.lock.waitBeforeRetry > Duration.zero) {
      _tick?.cancel();
      _tick = Timer.periodic(const Duration(seconds: 1), (t) {
        if (widget.lock.waitBeforeRetry == Duration.zero) t.cancel();
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final wait = widget.lock.waitBeforeRetry;
    final note = widget.lock.needsPasswordOnce
        ? l.lockedUpgradeMessage
        : widget.lock.biometricChanged
            ? l.biometricChangedMessage
            : null;

    return _AuthCardShell(
      headerColor: AppColors.canvasDark,
      badgeIcon: Icons.lock_rounded,
      title: l.lockedTitle,
      subtitle: l.lockedMessage,
      children: [
        if (note != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryCoral.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_outlined, color: AppColors.primaryCoral, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    note,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        _PinField(
          controller: _password,
          focusNode: _focus,
          label: l.password,
          error: wait > Duration.zero ? l.tooManyAttempts(wait.inSeconds + 1) : _error,
          autofocus: !widget.lock.biometricEnabled,
          allowAlphanumericToggle: true,
          onSubmitted: _unlock,
        ),
        const SizedBox(height: 24),
        Center(
          child: SizedBox(
            width: 210,
            child: PillActionButton(
              label: l.unlock,
              loading: _busy,
              onPressed: wait > Duration.zero ? null : _unlock,
            ),
          ),
        ),
        if (widget.lock.biometricEnabled) ...[
          const SizedBox(height: 22),
          Center(
            child: InkWell(
              onTap: _biometric,
              customBorder: const CircleBorder(),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE4E7EE)),
                ),
                child: const Icon(Icons.fingerprint_rounded, color: AppColors.primaryCoral, size: 26),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ConfirmBiometricScreen extends StatefulWidget {
  final AppLock lock;
  const _ConfirmBiometricScreen(this.lock);

  @override
  State<_ConfirmBiometricScreen> createState() => _ConfirmBiometricScreenState();
}

class _ConfirmBiometricScreenState extends State<_ConfirmBiometricScreen> {
  bool _busy = false;

  Future<void> _choose(bool use) async {
    final l = context.l10n;
    setState(() => _busy = true);
    await widget.lock.confirmBiometric(use: use, reason: l.biometricPromptConfirm, cancel: l.cancel);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _AuthCardShell(
      headerColor: AppColors.canvasDark,
      badgeIcon: Icons.fingerprint_rounded,
      title: l.biometricConfirmTitle,
      subtitle: l.biometricConfirmMessage,
      children: [
        Center(
          child: SizedBox(
            width: 220,
            child: PillActionButton(
              label: l.useBiometric,
              icon: Icons.fingerprint_rounded,
              loading: _busy,
              onPressed: () => _choose(true),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: _busy ? null : () => _choose(false),
            child: Text(l.notNow, style: const TextStyle(color: AppColors.textMuted)),
          ),
        ),
      ],
    );
  }
}

Future<bool> askPassword(
  BuildContext context,
  AppLock lock, {
  required String title,
  required String message,
  required String confirm,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => _PasswordDialog(lock: lock, title: title, message: message, confirm: confirm),
  );
  return ok ?? false;
}

class _PasswordDialog extends StatefulWidget {
  final AppLock lock;
  final String title, message, confirm;
  const _PasswordDialog({required this.lock, required this.title, required this.message, required this.confirm});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _password = TextEditingController();
  final _focus = FocusNode();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_password.text.isEmpty || _busy) return;
    setState(() => _busy = true);
    final ok = await widget.lock.checkPassword(_password.text);
    if (!mounted) return;
    if (ok) return Navigator.pop(context, true);
    _password.clear();
    setState(() {
      _busy = false;
      _error = context.l10n.wrongPassword;
    });
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      icon: const Icon(Icons.lock_outline_rounded, color: AppColors.primaryCoral),
      title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 16),
          _PinField(
            controller: _password,
            focusNode: _focus,
            label: l.password,
            error: _error,
            autofocus: true,
            allowAlphanumericToggle: true,
            onSubmitted: _check,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          onPressed: _busy ? null : _check,
          child: _busy
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(widget.confirm),
        ),
      ],
    );
  }
}
