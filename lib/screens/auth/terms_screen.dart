import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

/// Kullanım koşulları ve KVKK aydınlatma metni (kayıt ekranından açılır).
/// Ders projesi için hazırlanmış örnek metindir.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const _sections = [
    (
      'Kullanım koşulları',
      '${AppConstants.appName}, kullanıcıların bildiklerini kredi karşılığında '
          'öğrettiği bir yetenek takası uygulamasıdır. Krediler para değildir, '
          'satılamaz ve nakde çevrilemez. Kullanıcılar ilan, teklif, mesaj ve '
          'değerlendirmelerinde doğru bilgi vermeyi, başkalarına saygılı '
          'davranmayı ve yasalara aykırı içerik paylaşmamayı kabul eder. '
          'Kurallara aykırı içerikler moderatörler tarafından gizlenebilir, '
          'hesaplar askıya alınabilir.',
    ),
    (
      'Hangi verileri işliyoruz?',
      'Ad soyad, e-posta adresi, isteğe bağlı şehir, hakkımda metni ve profil '
          'fotoğrafı; açtığın ilanlar, verdiğin teklifler, mesajlar, '
          'değerlendirmeler ve kredi hareketlerin.',
    ),
    (
      'Neden işliyoruz?',
      'Hesabını oluşturmak ve güvenliğini sağlamak, ilan ve teklifleri '
          'eşleştirmek, kredi aktarımını yapmak, uyuşmazlıkları çözmek ve '
          'kötüye kullanımı önlemek için (KVKK md. 5/2-c sözleşmenin ifası, '
          '5/2-f meşru menfaat).',
    ),
    (
      'Nerede saklanıyor?',
      'Veriler Google Firebase (Cloud Firestore ve Authentication) '
          'sunucularında saklanır; bu nedenle yurt dışına aktarılabilir. '
          'Profilin ve ilanların uygulamadaki diğer kullanıcılara görünür; '
          'teklif tutarlarını sadece ilgili taraflar görür.',
    ),
    (
      'Hakların',
      'KVKK md. 11 kapsamında verilerine erişebilir, düzeltilmesini ve '
          'silinmesini isteyebilirsin. Profilini Profili düzenle ekranından '
          'değiştirebilir, hesabını Ayarlar > Hesabımı sil ile kalıcı olarak '
          'silebilirsin. Kredi hareketleri kayıt bütünlüğü için kişisel bilgi '
          'içermeden saklanır.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Koşullar ve KVKK')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md + 4),
            children: [
              for (final (title, text) in _sections) ...[
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
                const SizedBox(height: AppSpacing.lg),
              ],
              Text(
                'Bu metin ders projesi için hazırlanmış bir örnektir.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
