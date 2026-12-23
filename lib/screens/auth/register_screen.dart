import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_form_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/primary_button.dart';

/// Yeni hesap: ad, e-posta, şifre, koşullar onayı. Kayıtta 3 hoş geldin
/// kredisi verilir ve doğrulama e-postası gönderilir.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  // Kullanım koşulları ve KVKK aydınlatma metni onayı (zorunlu)
  bool _termsAccepted = false;
  bool _termsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateConfirm(String? value) {
    if ((value ?? '').isEmpty) return 'Şifreyi tekrar gir';
    if (value != _passwordController.text) return 'Şifreler aynı değil';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() => _termsError = !_termsAccepted);
    if (!formOk || !_termsAccepted) return;

    final auth = context.read<AuthFormProvider>();
    final ok = await auth.register(
      _nameController.text.trim(),
      _emailController.text,
      _passwordController.text,
    );
    if (!mounted) return;
    if (!ok) showAppSnackBar(context, auth.errorMessage ?? 'Kayıt yapılamadı.', isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthFormProvider>().isLoading;
    return AuthScaffold(
      title: 'Hesap oluştur',
      subtitle: 'Bildiğini öğret, öğrenmek istediğini bul.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Ad Soyad',
                prefixIcon: Icon(Icons.person_outline),
                counterText: '',
              ),
              validator: Validators.displayName,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'E-posta',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: 'Şifre (en az 6 karakter)',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Şifreyi göster' : 'Şifreyi gizle',
                  icon: Icon(_obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _confirmController,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Şifre tekrar',
                prefixIcon: Icon(Icons.lock_reset_outlined),
              ),
              validator: _validateConfirm,
            ),
            const SizedBox(height: AppSpacing.md),
            const _WelcomeCreditInfo(),
            const SizedBox(height: AppSpacing.sm),
            CheckboxListTile(
              value: _termsAccepted,
              onChanged: (v) => setState(() {
                _termsAccepted = v ?? false;
                if (_termsAccepted) _termsError = false;
              }),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: const Text(
                  'Kullanım koşullarını ve KVKK aydınlatma metnini okudum, kabul ediyorum.'),
              subtitle: _termsError
                  ? Text('Kayıt olmak için onaylamalısın.',
                      style: TextStyle(color: Theme.of(context).colorScheme.error))
                  : null,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.push(RoutePaths.terms),
                icon: const Icon(Icons.description_outlined, size: 18),
                label: const Text('Metni oku'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Kayıt ol',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Zaten hesabın var mı?'),
                TextButton(
                  onPressed:
                      isLoading ? null : () => context.go(RoutePaths.login),
                  child: const Text('Giriş yap'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeCreditInfo extends StatelessWidget {
  const _WelcomeCreditInfo();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.redeem_outlined, color: scheme.onSecondaryContainer),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Kayıt olunca hesabına ${AppConstants.welcomeCredits} hoş geldin '
              'kredisi eklenir. Her görüşme 1 saat; kredisini teklifler belirler.',
              style: TextStyle(color: scheme.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
