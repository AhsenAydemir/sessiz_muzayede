import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/geo_utils.dart';
import '../core/utils/link_opener.dart';
import 'location_permission.dart';
import 'meeting_map.dart';

/// Anlaşma ekranında yüz yüze görüşmenin yeri (14. tur): harita + benim
/// konumum + "1,2 km uzakta" + Yol tarifi. Konum izni daha önce verildiyse
/// konum kendiliğinden alınır; verilmediyse "Konumumu göster" ile istenir.
class MeetingLocationView extends StatefulWidget {
  const MeetingLocationView({super.key, required this.point});

  final LatLng point;

  @override
  State<MeetingLocationView> createState() => _MeetingLocationViewState();
}

class _MeetingLocationViewState extends State<MeetingLocationView> {
  LatLng? _me;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    getCurrentLocationIfAllowed().then((me) {
      if (mounted && me != null) setState(() => _me = me);
    });
  }

  Future<void> _showMe() async {
    setState(() => _locating = true);
    final me = await getCurrentLocation(context);
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (me != null) _me = me;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final me = _me;
    final distance = me == null
        ? null
        : Geolocator.distanceBetween(
            me.latitude, me.longitude, widget.point.latitude, widget.point.longitude);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MeetingMap(point: widget.point, me: me),
        if (distance != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.near_me_outlined, size: 18),
              const SizedBox(width: AppSpacing.xs),
              Text('${formatDistance(distance)} uzakta', style: theme.textTheme.bodyMedium),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => openExternalLink(context, directionsUrl(widget.point)),
              icon: const Icon(Icons.directions_outlined),
              label: const Text('Yol tarifi'),
            ),
            if (me == null)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: _locating ? null : _showMe,
                icon: _locating
                    ? const SizedBox.square(
                        dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location),
                label: const Text('Konumumu göster'),
              ),
          ],
        ),
      ],
    );
  }
}
