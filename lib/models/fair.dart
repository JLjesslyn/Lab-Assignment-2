import 'package:latlong2/latlong.dart';

class Fair {
  final String name;
  final String locationName;
  final int points;
  final LatLng coordinates;
  final double radiusInMeters;

  const Fair({
    required this.name,
    required this.locationName,
    required this.points,
    required this.coordinates,
    required this.radiusInMeters,
  });
}