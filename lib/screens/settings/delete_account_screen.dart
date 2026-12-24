import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';

/// Hesabı kalıcı olarak sil (Play Store ve KVKK gereği). Önce şifre ve süren
/// anlaşma (bloke kredi) kontrol edilir, sonra onay penceresi açılır.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    FocusScope.of(context).unfocus();
    if (_password.text.isEmpty) {
      setState(() => _error = 'Şifreni gir.');
      return;
    }
    final session = context.read<SessionProvider>();
    setState(() {
      _busy = true;
      _error = null;
    });
    // Önce şifre ve süren anlaşma kontrolü; onay penceresi ancak sonra
    final problem = await session.verifyForDeletion(_password.text);
    if (!mounted) return;
    if (problem != null) {
      setState(() {
        _busy = false;
        _error = problem;
      });
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: 'Hesabın kalıcı olarak silinsin mi?',
      message: 'Bu işlem geri alınamaz. Kalan kredilerin de silinir.',
      confirmLabel: 'Sil',
      destructive: true,
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _busy = false);
      return;
    }
    final error = await session.deleteAccount();
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = error;
      });
      return;
    }
    // Oturum kapandı; router giriş ekranına götürür
    showAppSnackBar(context, 'Hesabın silindi.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Hesabı sil')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md + 4),
            children: [
              Text('Silinince ne olur?', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              for (final line in const [
                'Profilin, profil fotoğrafın ve favorilerin silinir.',
                'Açık ilanların iptal edilir, bekleyen tekliflerin geri çekilir.',
                'Kalan kredilerin kullanılamaz hale gelir.',
                'Geçmiş anlaşma, mesaj ve değerlendirmelerde adın kayıt olarak kalır.',
                'Süren bir anlaşman varsa önce onu tamamlaman ya da iptal etmen gerekir.',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(child: Text(line)),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _password,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Şifren (güvenlik için)',
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: _error,
                  errorMaxLines: 3,
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Şifreyi göster' : 'Şifreyi gizle',
                    icon: Icon(_obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                ),
                onPressed: _busy ? null : _delete,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.delete_forever_outlined),
                label: const Text('Hesabı sil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
