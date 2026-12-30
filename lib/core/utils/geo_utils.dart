import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

/// Konum yardımcıları (Aşama 11, 14. tur: GPS + uygulama içi harita).
/// Firestore konumu GeoPoint, harita paketi (flutter_map) LatLng kullanır.

/// Konum bilinmiyorsa haritanın ilk açıldığı yer: Türkiye'nin ortası.
const LatLng defaultMapCenter = LatLng(39.0, 35.0);
const double defaultMapZoom = 5.5;

/// Bir yer seçildiğinde ya da GPS bulunduğunda kullanılan yakınlık.
const double placeZoom = 16;

/// OpenStreetMap harita karoları. Kullanım kuralı gereği uygulama kimliği
/// (userAgentPackageName) gönderilir ve haritada telif yazısı gösterilir.
const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const String osmUserAgent = 'com.sessizmuzayede.sessiz_muzayede';
const String osmAttribution = '© OpenStreetMap katkıcıları';

LatLng latLngFromGeo(GeoPoint geo) => LatLng(geo.latitude, geo.longitude);

GeoPoint geoFromLatLng(LatLng point) => GeoPoint(point.latitude, point.longitude);

/// 350 m, 1,2 km, 15 km (Türkçe ondalık virgül).
String formatDistance(double meters) {
  if (meters < 1000) return '${(meters / 10).round() * 10} m';
  final km = meters / 1000;
  if (km >= 10) return '${km.round()} km';
  return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
}

/// Google Haritalar'da bu noktaya yol tarifi (uygulama yüklüyse uygulamada açılır).
String directionsUrl(LatLng point) =>
    'https://www.google.com/maps/dir/?api=1&destination='
    '${point.latitude},${point.longitude}';
