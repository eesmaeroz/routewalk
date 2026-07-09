import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/widgets.dart';
import '../models/route_model.dart';
import 'tracking_screen.dart';

class MapScreen extends StatelessWidget {
  final RouteModel route;
  final double latitude;
  final double longitude;

  const MapScreen({
    super.key,
    required this.route,
    required this.latitude,
    required this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    final points = route.points;
    return Scaffold(
      body: Stack(children: [
        FlutterMap(
          options: MapOptions(
              initialCenter: LatLng(latitude, longitude), initialZoom: 14),
          children: [
            TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.routewalk.app'),
            if (points.isNotEmpty)
              PolylineLayer(polylines: [
                Polyline(points: points, strokeWidth: 4, color: kGreen)
              ]),
            MarkerLayer(markers: [
              Marker(
                point: LatLng(latitude, longitude),
                width: 40, height: 40,
                child: Container(
                  decoration: BoxDecoration(color: kGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3)),
                  child: const Icon(Icons.directions_walk,
                      color: Colors.white, size: 20),
                ),
              )
            ]),
          ],
        ),
        Positioned(
          top: 48, left: 16, right: 16,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kBorder)),
            child: Row(children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                      color: kBg, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.arrow_back_ios_new,
                      size: 14, color: kInk),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(route.title, style: const TextStyle(color: kInk,
                    fontSize: 16, fontWeight: FontWeight.bold)),
                Text('${route.distance} km · ${route.duration}',
                    style: const TextStyle(color: kMuted, fontSize: 12)),
              ])),
            ]),
          ),
        ),
        Positioned(
          bottom: 32, left: 16, right: 16,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kBorder)),
              child: Text('📖  ${route.story}',
                  style: const TextStyle(color: kMuted, fontSize: 13,
                      fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            GreenButton(
              label: 'Yürüyüşü Başlat →',
              isLoading: false,
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => TrackingScreen(
                  route: route,
                  latitude: latitude,
                  longitude: longitude,
                  routePoints: points,
                ),
              )),
            ),
          ]),
        ),
      ]),
    );
  }
}