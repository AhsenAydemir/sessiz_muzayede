import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/geo_utils.dart';
import '../../widgets/location_permission.dart';
import '../../widgets/meeting_map.dart';

/// Konum seç (yüz yüze görüşme, sadece ilan sahibi; 14. tur).
/// Harita telefonun GPS konumunda açılır; buluşma yerine dokunulur, iğne
/// oraya düşer, "Bu konumu kullan" seçilen noktayı geri döndürür.
Future<LatLng?> pickMeetingLocation(BuildContext context, {LatLng? initial}) {
  return Navigator.of(context).push<LatLng>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => LocationPickerScreen(initial: initial),
    ),
  );
}

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  final LatLng? initial;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _map = MapController();
  late LatLng? _picked = widget.initial;
  LatLng? _me;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    // Daha önce seçilmiş yer yoksa harita kullanıcının konumunda açılsın
    if (widget.initial == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
    }
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final me = await getCurrentLocation(context);
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (me != null) _me = me;
    });
    if (me != null) _map.move(me, placeZoom);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Konum seç')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: widget.initial ?? defaultMapCenter,
              initialZoom: widget.initial == null ? defaultMapZoom : placeZoom,
              // Döndürme kapalı: kuzey hep yukarıda
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (_, point) => setState(() => _picked = point),
            ),
            children: [
              TileLayer(urlTemplate: osmTileUrl, userAgentPackageName: osmUserAgent),
              MarkerLayer(
                markers: [
                  if (_me != null) myLocationMarker(_me!),
                  if (_picked != null) placeMarker(_picked!),
                ],
              ),
            ],
          ),
          const MapAttribution(),
          // Üstte kısa yönerge
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.md,
            child: Material(
              color: theme.colorScheme.surface,
              elevation: 2,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm + 4),
                child: Row(
                  children: [
                    const Icon(Icons.touch_app_outlined),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _picked == null
                            ? 'Buluşma yerine dokun.'
                            : 'Yeri değiştirmek için başka bir noktaya dokun.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_locating) const Center(child: CircularProgressIndicator()),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Konumum',
        onPressed: _locating ? null : _locate,
        child: const Icon(Icons.my_location),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: _picked == null ? null : () => Navigator.of(context).pop(_picked),
            icon: const Icon(Icons.check),
            label: const Text('Bu konumu kullan'),
          ),
        ),
      ),
    );
  }
}
