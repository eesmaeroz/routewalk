import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/route_model.dart';

class RouteService {
  static Future<List<RouteModel>> generateRoutes({
    required double lat,
    required double lon,
    required int distanceKm,
  }) async {
    final offset = distanceKm * 0.002;
    final configs = [
      {
        'title': 'Tarihi Güzergâh',
        'icon': '🏛️',
        'story': 'Şehrin tarihi dokusunu adım adım keşfet',
        'waypoints': [
          [lon, lat], [lon + offset, lat + offset * 0.5],
          [lon + offset * 0.5, lat + offset], [lon, lat]
        ],
      },
      {
        'title': 'Doğa & Parklar',
        'icon': '🌿',
        'story': 'Şehrin yeşil nefes noktalarından geç',
        'waypoints': [
          [lon, lat], [lon - offset, lat + offset * 0.5],
          [lon - offset * 0.5, lat + offset], [lon, lat]
        ],
      },
      {
        'title': 'Sessiz Sokaklar',
        'icon': '🏘️',
        'story': 'Yerel mahalle dokusunu yavaş yavaş keşfet',
        'waypoints': [
          [lon, lat], [lon + offset * 0.3, lat - offset],
          [lon - offset * 0.3, lat - offset * 0.5], [lon, lat]
        ],
      },
    ];

    List<RouteModel> routes = [];
    for (final config in configs) {
      try {
        final waypoints = config['waypoints'] as List;
        final coords = waypoints.map((w) => '${w[0]},${w[1]}').join(';');
        final url = Uri.parse(
            'https://router.project-osrm.org/route/v1/foot/$coords?overview=full&geometries=geojson');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final route = data['routes'][0];
          final distM = route['distance'] as num;
          final durS = route['duration'] as num;
          final dKm = (distM / 1000).toStringAsFixed(1);
          final mins = (durS / 60).round();
          final h = mins ~/ 60;
          final m = mins % 60;

          routes.add(RouteModel(
            title: config['title'] as String,
            icon: config['icon'] as String,
            story: config['story'] as String,
            distance: dKm,
            duration: h > 0 ? '~${h}s ${m}dk' : '~${m}dk',
            difficulty: distM < 4000 ? 'Kolay' : distM < 8000 ? 'Orta' : 'Zorlu',
            geometry: route['geometry'],
          ));
        }
      } catch (e) {
        routes.add(RouteModel(
          title: config['title'] as String,
          icon: config['icon'] as String,
          story: config['story'] as String,
          distance: '$distanceKm.0',
          duration: '~1s',
          difficulty: 'Kolay',
        ));
      }
    }
    return routes;
  }
}