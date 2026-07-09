import 'package:latlong2/latlong.dart';

class RouteModel {
  final String title;
  final String icon;
  final String story;
  final String distance;
  final String duration;
  final String difficulty;
  final Map<String, dynamic>? geometry;

  RouteModel({
    required this.title,
    required this.icon,
    required this.story,
    required this.distance,
    required this.duration,
    required this.difficulty,
    this.geometry,
  });

  List<LatLng> get points {
    try {
      final coords = geometry!['coordinates'] as List;
      return coords
          .map((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
          .toList();
    } catch (e) {
      return [];
    }
  }
}