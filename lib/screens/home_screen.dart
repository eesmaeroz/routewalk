import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../widgets/widgets.dart';
import 'profile_screen.dart';
import 'route_selection_screen.dart';
import 'social_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedDistance = 5;
  String locationText = 'Konum alınıyor...';
  bool isLoadingLocation = true;
  Position? currentPosition;
  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          locationText = 'Konum izni verilmedi';
          isLoadingLocation = false;
        });
        return;
      }
      Position position = await Geolocator.getCurrentPosition();
      currentPosition = position;
      setState(() {
        locationText =
            '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        isLoadingLocation = false;
      });
    } catch (e) {
      setState(() {
        locationText = 'Konum alınamadı';
        isLoadingLocation = false;
      });
    }
  }

  String get _firstName {
    final name = user?.displayName ?? user?.email ?? 'Gezgin';
    return name.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Merhaba,',
                        style: TextStyle(color: kMuted, fontSize: 14)),
                    Text('$_firstName 👋',
                        style: const TextStyle(color: kInk, fontSize: 22,
                            fontWeight: FontWeight.bold)),
                  ]),
                  Row(children: [
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const SocialScreen())),
                      child: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: kGreenPale,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: kBorder)),
                        child: const Icon(Icons.people_outline,
                            color: kGreen, size: 22),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const ProfileScreen())),
                      child: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: kGreenPale,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: kBorder)),
                        child: const Icon(Icons.person_outline,
                            color: kGreen, size: 22),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => FirebaseAuth.instance.signOut(),
                      child: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: kGreen,
                            borderRadius: BorderRadius.circular(14)),
                        child: Center(child: Text(
                          _firstName[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white,
                              fontWeight: FontWeight.bold, fontSize: 18),
                        )),
                      ),
                    ),
                  ]),
                ],
              ),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.location_on, color: kGreenLight, size: 14),
                const SizedBox(width: 4),
                Text(isLoadingLocation ? 'Konum alınıyor...' : locationText,
                    style: const TextStyle(color: kMuted, fontSize: 12)),
              ]),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: kGreen,
                    borderRadius: BorderRadius.circular(24)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('Bugün nereye?',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text('Rotanı oluştur',
                      style: TextStyle(color: Colors.white, fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Row(
                    children: [5, 10, 15, 0].map((km) {
                      final isSelected = selectedDistance == km;
                      final label = km == 0 ? 'Özel' : '$km km';
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => selectedDistance = km),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(label, style: TextStyle(
                                color: isSelected ? kGreen : Colors.white,
                                fontWeight: FontWeight.bold, fontSize: 13)),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => RouteSelectionScreen(
                    distanceKm: selectedDistance == 0 ? 5 : selectedDistance,
                    latitude: currentPosition?.latitude ?? 41.0265,
                    longitude: currentPosition?.longitude ?? 28.9369,
                  ),
                )),
                child: Container(
                  width: double.infinity, padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: kEarth,
                      borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text('Rota Öner',
                            style: TextStyle(color: Colors.white, fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        Text(selectedDistance == 0
                            ? 'Özel mesafe'
                            : '$selectedDistance km güzergâh',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ]),
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.arrow_forward,
                            color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Bu hafta', style: TextStyle(color: kInk,
                  fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users').doc(user?.uid).snapshots(),
                builder: (context, snapshot) {
                  final data =
                      snapshot.data?.data() as Map<String, dynamic>?;
                  final totalKm =
                      (data?['totalDistanceKm'] ?? 0).toStringAsFixed(1);
                  final totalActivities = data?['totalActivities'] ?? 0;
                  final streak = data?['currentStreak'] ?? 0;
                  return Column(children: [
                    Row(children: [
                      Expanded(child: StatCard(
                          icon: Icons.directions_walk,
                          value: '$totalActivities',
                          label: 'Aktivite',
                          color: kGreenPale, iconColor: kGreen)),
                      const SizedBox(width: 12),
                      Expanded(child: StatCard(
                          icon: Icons.straighten,
                          value: '$totalKm km',
                          label: 'Toplam',
                          color: kEarthPale, iconColor: kEarth)),
                    ]),
                    if (streak > 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: kEarthPale,
                            borderRadius: BorderRadius.circular(16)),
                        child: Row(children: [
                          const Text('🔥',
                              style: TextStyle(fontSize: 24)),
                          const SizedBox(width: 12),
                          Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text('$streak Günlük Seri!',
                                style: const TextStyle(color: kEarth,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            const Text('Harika gidiyorsun, devam et!',
                                style: TextStyle(color: kMuted, fontSize: 12)),
                          ]),
                        ]),
                      ),
                    ],
                  ]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}