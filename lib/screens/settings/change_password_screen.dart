import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_form_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';

/// Şifreyi değiştir: mevcut şifre + yeni şifre (iki kez). Mevcut şifre
/// unutulduysa sıfırlama e-postası gönderilir.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context
        .read<SessionProvider>()
        .changePassword(_current.text, _new.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) {
      showAppSnackBar(context, 'Şifren değiştirildi.');
      Navigator.of(context).pop();
    }
  }

  Future<void> _forgot() async {
    final email = context.read<SessionProvider>().email;
    if (email == null) return;
    final ok = await showConfirmDialog(
      context,
      title: 'Şifreni mi unuttun?',
      message: '$email adresine şifre sıfırlama e-postası gönderilsin mi?',
      confirmLabel: 'Gönder',
    );
    if (!ok || !mounted) return;
    final auth = context.read<AuthFormProvider>();
    final sent = await auth.sendPasswordReset(email);
    if (!mounted) return;
    showAppSnackBar(
      context,
      sent ? 'E-posta gönderildi.' : (auth.errorMessage ?? 'Gönderilemedi.'),
      isError: !sent,
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _obscure ? 'Şifreyi göster' : 'Şifreyi gizle',
          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Şifreyi değiştir')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md + 4),
              children: [
                TextFormField(
                  controller: _current,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.password],
                  decoration: _decoration('Mevcut şifre'),
                  validator: (v) => (v ?? '').isEmpty ? 'Mevcut şifreni gir' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _new,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: _decoration('Yeni şifre'),
                  validator: (v) {
                    final base = Validators.password(v);
                    if (base != null) return base;
                    return v == _current.text ? 'Yeni şifre eskisiyle aynı olamaz' : null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _repeat,
                  obscureText: _obscure,
                  decoration: _decoration('Yeni şifre (tekrar)'),
                  validator: (v) => v == _new.text ? null : 'Şifreler aynı değil',
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(_error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Kaydet'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: _busy ? null : _forgot,
                  child: const Text('Şifreni mi unuttun?'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
