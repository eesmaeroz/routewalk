import 'package:flutter/material.dart';
import '../widgets/widgets.dart';
import '../models/route_model.dart';
import '../services/route_service.dart';
import 'map_screen.dart';

class RouteSelectionScreen extends StatefulWidget {
  final int distanceKm;
  final double latitude;
  final double longitude;

  const RouteSelectionScreen({
    super.key,
    required this.distanceKm,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<RouteSelectionScreen> createState() => _RouteSelectionScreenState();
}

class _RouteSelectionScreenState extends State<RouteSelectionScreen> {
  int? selectedIndex;
  bool isLoading = true;
  List<RouteModel> routes = [];

  @override
  void initState() {
    super.initState();
    _generateRoutes();
  }

  Future<void> _generateRoutes() async {
    setState(() => isLoading = true);
    final result = await RouteService.generateRoutes(
      lat: widget.latitude,
      lon: widget.longitude,
      distanceKm: widget.distanceKm,
    );
    setState(() {
      routes = result;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: kCard,
                        borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
                    child: const Icon(Icons.arrow_back_ios_new, size: 16, color: kInk),
                  ),
                ),
                const SizedBox(width: 16),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${widget.distanceKm} km rota önerileri',
                      style: const TextStyle(color: kInk, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('📍 ${widget.latitude.toStringAsFixed(3)}, ${widget.longitude.toStringAsFixed(3)}',
                      style: const TextStyle(color: kMuted, fontSize: 12)),
                ]),
              ]),
            ),
            if (isLoading)
              const Expanded(child: Center(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: kGreen),
                  SizedBox(height: 16),
                  Text('Rotalar hesaplanıyor...', style: TextStyle(color: kMuted, fontSize: 14)),
                ],
              )))
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: routes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final route = routes[index];
                    final isSelected = selectedIndex == index;
                    return GestureDetector(
                      onTap: () => setState(() => selectedIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? kGreenPale : kCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: isSelected ? kGreen : kBorder,
                              width: isSelected ? 2 : 1),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Text(route.icon, style: const TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(route.title, style: const TextStyle(color: kInk,
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                              Text('${route.distance} km gerçek mesafe',
                                  style: const TextStyle(color: kMuted, fontSize: 12)),
                            ])),
                            if (index == 0)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: kGreenPale,
                                    borderRadius: BorderRadius.circular(8)),
                                child: const Text('Önerilen',
                                    style: TextStyle(color: kGreen, fontSize: 11,
                                        fontWeight: FontWeight.w600)),
                              ),
                          ]),
                          const SizedBox(height: 12),
                          Row(children: [
                            RouteChip(Icons.straighten, '${route.distance} km'),
                            const SizedBox(width: 8),
                            RouteChip(Icons.access_time, route.duration),
                            const SizedBox(width: 8),
                            RouteChip(Icons.trending_up, route.difficulty),
                          ]),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(10)),
                            child: Row(children: [
                              const Text('📖', style: TextStyle(fontSize: 13)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(route.story,
                                  style: const TextStyle(color: kMuted, fontSize: 12,
                                      fontStyle: FontStyle.italic))),
                            ]),
                          ),
                        ]),
                      ),
                    );
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: GreenButton(
                label: selectedIndex != null
                    ? '${routes[selectedIndex!].title} → Başlat'
                    : 'Bir rota seç',
                isLoading: false,
                onPressed: selectedIndex != null
                    ? () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => MapScreen(
                          route: routes[selectedIndex!],
                          latitude: widget.latitude,
                          longitude: widget.longitude,
                        )))
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}