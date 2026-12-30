import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/geo_utils.dart';
import '../../core/utils/link_opener.dart';
import '../../models/agreement.dart';
import '../../providers/agreement_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/meeting_map.dart';
import '../../widgets/primary_button.dart';
import 'location_picker_screen.dart';

/// Görüşmeyi planla / düzenle (sadece ilan sahibi): Online (Meet bağlantısı)
/// ya da Yüz yüze (haritada seçilen nokta + isteğe bağlı not; 14. tur) +
/// zorunlu tarih-saat. Karşı tarafa uymazsa mesajlaşıp ilan sahibi düzenler.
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

class _MeetingSheetState extends State<_MeetingSheet> with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  late MeetingType _type = widget.agreement.meetingType ?? MeetingType.online;
  late final _link = TextEditingController(
      text: widget.agreement.meetingType == MeetingType.online
          ? widget.agreement.meetingLink ?? ''
          : '');
  late final _place = TextEditingController(text: widget.agreement.meetingPlace ?? '');
  late LatLng? _geo = widget.agreement.meetingGeo == null
      ? null
      : latLngFromGeo(widget.agreement.meetingGeo!);
  late DateTime? _at = widget.agreement.meetingAt;
  String? _error;

  // Meet pano önerisi (14. tur): "Meet'te toplantı oluştur"a basıp geri
  // dönünce panodaki Meet bağlantısı tek dokunuşla kullanılır. Pano sadece
  // bu durumda okunur (Android panoyu okuyan uygulamayı kısa bir uyarıyla
  // bildirir).
  bool _waitingForMeet = false;
  String? _suggestedLink;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _link.dispose();
    _place.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingForMeet) {
      _waitingForMeet = false;
      _checkClipboardForMeet();
    }
  }

  Future<void> _openMeet() async {
    _waitingForMeet = true;
    await openExternalLink(context, newMeetUrl);
  }

  Future<void> _checkClipboardForMeet() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final link = extractMeetingLink(data?.text ?? '');
    if (!mounted) return;
    final isMeet = Uri.tryParse(link)?.host == 'meet.google.com' && isValidMeetingLink(link);
    setState(() => _suggestedLink = isMeet && link != _link.text ? link : null);
  }

  void _useSuggestedLink() {
    setState(() {
      _link.text = _suggestedLink!;
      _suggestedLink = null;
      _error = null;
    });
  }

  /// Panodaki bağlantıyı kutuya yapıştırır.
  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    // Paylaşım metninden sadece bağlantıyı al
    final text = extractMeetingLink(data?.text ?? '');
    if (!mounted) return;
    if (text.isEmpty) {
      setState(() => _error = 'Panoda bağlantı yok. Önce Meet\'ten kopyala.');
      return;
    }
    setState(() {
      _link.text = text;
      _suggestedLink = null;
      _error = null;
    });
  }

  Future<void> _pickLocation() async {
    FocusScope.of(context).unfocus();
    final picked = await pickMeetingLocation(context, initial: _geo);
    if (picked == null || !mounted) return;
    setState(() {
      _geo = picked;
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
    final online = _type == MeetingType.online;
    // Elle yapıştırılan metin de temizlensin (önündeki yazı, eksik https)
    if (online) {
      final cleaned = extractMeetingLink(_link.text);
      if (cleaned != _link.text) _link.text = cleaned;
    }
    final formOk = _formKey.currentState?.validate() ?? false;
    if (!online && _geo == null) {
      setState(() => _error = 'Buluşma yerini haritada seç.');
      return;
    }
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
      link: online ? _link.text : null,
      place: _place.text,
      geo: online ? null : geoFromLatLng(_geo!),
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
                onPressed: _openMeet,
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
              if (_suggestedLink != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Material(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
                    child: Row(
                      children: [
                        const Icon(Icons.content_paste_go),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Kopyaladığın bağlantı:\n${_suggestedLink!.replaceFirst('https://', '')}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        FilledButton(
                          onPressed: _useSuggestedLink,
                          child: const Text('Kullan'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
                    onPressed: _paste,
                  ),
                ),
                validator: (v) => isValidMeetingLink(extractMeetingLink(v ?? ''))
                    ? null
                    : 'Geçerli bir bağlantı yapıştır (ör. meet.google.com/abc-defg-hij)',
              ),
            ] else ...[
              // Haritada buluşma yerini seç (GPS konumunda açılır)
              if (_geo != null) ...[
                MeetingMap(point: _geo!, height: 150),
                const SizedBox(height: AppSpacing.sm),
              ],
              OutlinedButton.icon(
                onPressed: _pickLocation,
                icon: Icon(_geo == null ? Icons.add_location_alt_outlined : Icons.edit_location_alt_outlined),
                label: Text(_geo == null ? 'Konum seç' : 'Konumu değiştir'),
              ),
              const SizedBox(height: AppSpacing.md),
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
