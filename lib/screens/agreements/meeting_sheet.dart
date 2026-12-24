import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/link_opener.dart';
import '../../models/agreement.dart';
import '../../providers/agreement_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/primary_button.dart';

/// Görüşmeyi planla / düzenle (sadece ilan sahibi): Online (Meet bağlantısı)
/// ya da Yüz yüze (Haritalar konum bağlantısı + isteğe bağlı not) + zorunlu
/// tarih-saat. Karşı tarafa uymazsa mesajlaşıp ilan sahibi düzenler.
/// Kaydedilince true döner.
Future<bool> showMeetingSheet(BuildContext context, Agreement agreement) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _MeetingSheet(agreement: agreement),
  );
  return result ?? false;
}

class _MeetingSheet extends StatefulWidget {
  const _MeetingSheet({required this.agreement});

  final Agreement agreement;

  @override
  State<_MeetingSheet> createState() => _MeetingSheetState();
}

class _MeetingSheetState extends State<_MeetingSheet> {
  final _formKey = GlobalKey<FormState>();
  late MeetingType _type = widget.agreement.meetingType ?? MeetingType.online;
  // Online ve yüz yüze bağlantıları ayrı tutulur; tür değişince kaybolmasın
  late final _link = TextEditingController(
      text: widget.agreement.meetingType == MeetingType.online
          ? widget.agreement.meetingLink ?? ''
          : '');
  late final _mapLink = TextEditingController(
      text: widget.agreement.meetingType == MeetingType.inPerson
          ? widget.agreement.meetingLink ?? ''
          : '');
  late final _place = TextEditingController(text: widget.agreement.meetingPlace ?? '');
  late DateTime? _at = widget.agreement.meetingAt;
  String? _error;

  @override
  void dispose() {
    _link.dispose();
    _mapLink.dispose();
    _place.dispose();
    super.dispose();
  }

  /// Panodaki bağlantıyı kutuya yapıştırır (Meet ya da Haritalar).
  Future<void> _paste(TextEditingController target, String from) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    // Paylaşım metninden sadece bağlantıyı al
    final text = extractMeetingLink(data?.text ?? '');
    if (!mounted) return;
    if (text.isEmpty) {
      setState(() => _error = 'Panoda bağlantı yok. Önce $from kopyala.');
      return;
    }
    setState(() {
      target.text = text;
      _error = null;
    });
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _at ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at ?? now),
    );
    if (time == null || !mounted) return;
    setState(() => _at = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    // Elle yapıştırılan metin de temizlensin (önündeki yazı, eksik https)
    final active = _type == MeetingType.online ? _link : _mapLink;
    final cleaned = extractMeetingLink(active.text);
    if (cleaned != active.text) active.text = cleaned;
    final formOk = _formKey.currentState?.validate() ?? false;
    if (_at == null) {
      setState(() => _error = 'Görüşmenin tarihini ve saatini seç.');
      return;
    }
    if (!formOk) return;
    final provider = context.read<AgreementProvider>();
    final ok = await provider.saveMeeting(
      agreement: widget.agreement,
      actorId: context.read<SessionProvider>().uid ?? '',
      type: _type,
      link: active.text,
      place: _place.text,
      at: _at,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = provider.errorMessage ?? 'Kaydedilemedi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.watch<AgreementProvider>().isBusy;
    // Klavye açılınca taşmasın: içerik kaydırılabilir
    return SingleChildScrollView(
      child: Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Görüşmeyi planla', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Görüşme 1 saat. Karşı tarafa uymazsa mesajlaşın, sonra buradan '
              'düzenle. Bilgi değişirse ikinizin de tekrar "Hazırım" demesi gerekir.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            SegmentedButton<MeetingType>(
              segments: const [
                ButtonSegment(
                  value: MeetingType.online,
                  label: Text('Online'),
                  icon: Icon(Icons.videocam_outlined),
                ),
                ButtonSegment(
                  value: MeetingType.inPerson,
                  label: Text('Yüz yüze'),
                  icon: Icon(Icons.place_outlined),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_type == MeetingType.online) ...[
              // 1) Meet'te toplantı aç, 2) bağlantıyı kopyala, 3) buraya yapıştır
              OutlinedButton.icon(
                onPressed: () => openExternalLink(context, newMeetUrl),
                icon: const Icon(Icons.video_call_outlined),
                label: const Text('Meet\'te toplantı oluştur'),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Meet açılınca toplantı bağlantısını kopyala, buraya yapıştır. '
                'Karşı taraf aynı bağlantıyla aynı toplantıya girer.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _link,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Görüşme bağlantısı',
                  hintText: 'https://meet.google.com/...',
                  suffixIcon: IconButton(
                    tooltip: 'Panodan yapıştır',
                    icon: const Icon(Icons.content_paste),
                    onPressed: () => _paste(_link, 'Meet\'ten'),
                  ),
                ),
                validator: (v) => isValidMeetingLink(extractMeetingLink(v ?? ''))
                    ? null
                    : 'Geçerli bir bağlantı yapıştır (ör. meet.google.com/abc-defg-hij)',
              ),
            ] else ...[
              // 1) Haritalar'da yeri seç, 2) Paylaş > Bağlantıyı kopyala, 3) yapıştır
              OutlinedButton.icon(
                onPressed: () => openExternalLink(context, mapsUrl),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Haritada seç'),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Haritalar\'da buluşma yerine dokun, Paylaş > Bağlantıyı kopyala '
                'de, buraya yapıştır.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _mapLink,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Konum bağlantısı',
                  hintText: 'https://maps.app.goo.gl/...',
                  suffixIcon: IconButton(
                    tooltip: 'Panodan yapıştır',
                    icon: const Icon(Icons.content_paste),
                    onPressed: () => _paste(_mapLink, 'Haritalar\'dan'),
                  ),
                ),
                validator: (v) => isValidMapsLink(extractMeetingLink(v ?? ''))
                    ? null
                    : 'Google Haritalar konum bağlantısı yapıştır',
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _place,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Not (isteğe bağlı)',
                  hintText: 'Örn. Giriş katı, kapının önü',
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _pickDateTime,
              icon: const Icon(Icons.event_outlined),
              label: Text(_at == null ? 'Tarih ve saat seç' : formatDateTime(_at)),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Kaydet',
              icon: Icons.check,
              isLoading: busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    ),
    );
  }
}
