import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_form_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/primary_button.dart';

/// Şifre sıfırlama bağlantısı gönderir.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _sentTo;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthFormProvider>();
    final email = _emailController.text.trim();
    final ok = await auth.sendPasswordReset(email);
    if (!mounted) return;
    if (ok) {
      setState(() => _sentTo = email);
    } else {
      showAppSnackBar(context, auth.errorMessage ?? 'Gönderilemedi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthFormProvider>().isLoading;
    return AuthScaffold(
      showAppBar: true,
      title: 'Şifreni mi unuttun?',
      subtitle: 'E-postanı yaz, sana sıfırlama bağlantısı gönderelim.',
      child: _sentTo != null
          ? _SentInfo(email: _sentTo!)
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'E-posta',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Bağlantı gönder',
                    icon: Icons.send_outlined,
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
    );
  }
}

class _SentInfo extends StatelessWidget {
  const _SentInfo({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(Icons.mark_email_read_outlined,
                    color: theme.colorScheme.primary, size: 32),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    '$email adresine şifre sıfırlama bağlantısı gönderdik. '
                    'Gelen kutunu ve spam klasörünü kontrol et.',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton(
          onPressed: () => context.go(RoutePaths.login),
          child: const Text('Girişe dön'),
        ),
      ],
    );
  }
}
