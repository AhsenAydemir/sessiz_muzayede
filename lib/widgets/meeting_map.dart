import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/geo_utils.dart';

/// Buluşma noktasını gösteren küçük harita (OpenStreetMap).
/// Kırmızı iğne = buluşma yeri, mavi nokta = benim konumum (biliniyorsa).
/// Sayfa kaydırılırken harita kaymasın diye sadece yakınlaştırma açık.
class MeetingMap extends StatelessWidget {
  const MeetingMap({
    super.key,
    required this.point,
    this.me,
    this.height = 200,
  });

  final LatLng point;
  final LatLng? me;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: placeZoom - 1,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
                ),
              ),
              children: [
                TileLayer(urlTemplate: osmTileUrl, userAgentPackageName: osmUserAgent),
                MarkerLayer(
                  markers: [
                    if (me != null) myLocationMarker(me!),
                    placeMarker(point),
                  ],
                ),
              ],
            ),
            const MapAttribution(),
          ],
        ),
      ),
    );
  }
}

/// Buluşma yeri: iğnenin ucu noktaya denk gelir.
Marker placeMarker(LatLng point) => Marker(
      point: point,
      width: 48,
      height: 48,
      alignment: Alignment.topCenter,
      child: const Icon(Icons.location_on, size: 48, color: AppColors.heart),
    );

/// Benim konumum: beyaz çerçeveli mavi nokta.
Marker myLocationMarker(LatLng point) => Marker(
      point: point,
      width: 22,
      height: 22,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2F6BFF),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
      ),
    );

/// OpenStreetMap kullanım koşulu: haritanın üstünde telif yazısı.
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    // Sol altta: sağ alttaki "Konumum" butonunun altında kalmasın
    return Positioned(
      left: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        color: Colors.white.withValues(alpha: 0.85),
        child: const Text(
          osmAttribution,
          style: TextStyle(fontSize: 10, color: Colors.black87),
        ),
      ),
    );
  }
}
