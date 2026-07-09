import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/widgets.dart';
import '../models/route_model.dart';
import '../services/story_service.dart';

class TrackingScreen extends StatefulWidget {
  final RouteModel route;
  final double latitude;
  final double longitude;
  final List<LatLng> routePoints;

  const TrackingScreen({
    super.key,
    required this.route,
    required this.latitude,
    required this.longitude,
    required this.routePoints,
  });

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late Stopwatch _stopwatch;
  double _distanceCovered = 0;
  double _currentSpeed = 0;
  LatLng? _currentPosition;
  bool _isRunning = true;
  bool _isPaused = false;
  List<String> _earnedBadges = [];
  int _currentStreak = 0;
  double _lastStoryKm = 0;
  Map<String, dynamic>? _currentStory;
  bool _loadingStory = false;
  List<LatLng> _trackedPoints = [];

  StreamSubscription<Position>? _positionSubscription;
  Timer? _timer;

  double get _calories => _distanceCovered * 70 * 1.036;

  double get _pace => _distanceCovered > 0
      ? _stopwatch.elapsed.inSeconds / 60 / _distanceCovered
      : 0;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _currentPosition = LatLng(widget.latitude, widget.longitude);
    _trackedPoints.add(_currentPosition!);
    _startTracking();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _isRunning && !_isPaused) setState(() {});
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _startTracking() {
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, distanceFilter: 5),
    ).listen((Position position) {
      if (!mounted || !_isRunning || _isPaused) return;
      final newPos = LatLng(position.latitude, position.longitude);
      if (_currentPosition != null) {
        final dist = const Distance().as(
            LengthUnit.Meter, _currentPosition!, newPos);
        setState(() {
          _distanceCovered += dist / 1000;
          _currentSpeed = position.speed * 3.6;
          _currentPosition = newPos;
          _trackedPoints.add(newPos);
        });
        if (_distanceCovered - _lastStoryKm >= 1.0) {
          _lastStoryKm = _distanceCovered;
          _fetchStory();
        }
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _stopwatch.stop();
      } else {
        _stopwatch.start();
      }
    });
  }

  Future<void> _fetchStory() async {
    if (_currentPosition == null || _loadingStory) return;
    setState(() => _loadingStory = true);
    final story = await StoryService.fetchStory(
        _currentPosition!.latitude, _currentPosition!.longitude);
    if (mounted) {
      setState(() {
        _currentStory = story;
        _loadingStory = false;
      });
    }
  }

  String get _elapsedTime {
    final s = _stopwatch.elapsed;
    final h = s.inHours;
    final m = s.inMinutes % 60;
    final sec = s.inSeconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  double get _totalDistance {
    try { return double.parse(widget.route.distance); }
    catch (_) { return 5.0; }
  }

  double get _progress => (_distanceCovered / _totalDistance).clamp(0.0, 1.0);

  String _badgeName(String id) {
    const names = {
      'first_walk': '🚶 İlk Yürüyüş',
      '5km_club': '⭐ 5 km Kulübü',
      '10km_club': '🌟 10 km Kulübü',
      '50km_club': '🏆 50 km Kulübü',
      '100km_club': '👑 100 km Kulübü',
      'streak_3': '🔥 3 Günlük Seri',
      'streak_7': '⚡ 7 Günlük Seri',
    };
    return names[id] ?? id;
  }

  void _stopActivity() {
    _stopwatch.stop();
    _positionSubscription?.cancel();
    _timer?.cancel();
    setState(() => _isRunning = false);
    _saveActivity();
  }

  Future<void> _saveActivity() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await FirebaseFirestore.instance.collection('activities').add({
        'userId': user.uid,
        'title': widget.route.title,
        'distanceKm': double.parse(_distanceCovered.toStringAsFixed(2)),
        'durationSeconds': _stopwatch.elapsed.inSeconds,
        'avgSpeedKmh': double.parse(_currentSpeed.toStringAsFixed(1)),
        'calories': _calories.toStringAsFixed(0),
        'routeType': widget.route.title,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      await userRef.set({
        'totalDistanceKm': FieldValue.increment(
            double.parse(_distanceCovered.toStringAsFixed(2))),
        'totalActivities': FieldValue.increment(1),
        'lastActiveDate': FieldValue.serverTimestamp(),
        'displayName': user.displayName ?? '',
        'email': user.email ?? '',
      }, SetOptions(merge: true));

      final userDoc = await userRef.get();
      final data = userDoc.data();
      int currentStreak = data?['currentStreak'] ?? 0;
      int longestStreak = data?['longestStreak'] ?? 0;

      if (data != null && data['lastActiveDate'] != null) {
        final lastActive = (data['lastActiveDate'] as Timestamp).toDate();
        final diff = DateTime.now().difference(lastActive).inDays;
        if (diff == 1) { currentStreak += 1; }
        else if (diff > 1) { currentStreak = 1; }
      } else { currentStreak = 1; }

      if (currentStreak > longestStreak) longestStreak = currentStreak;

      final List<String> newBadges = [];
      final existingBadges = List<String>.from(data?['badges'] ?? []);
      final totalKm = (data?['totalDistanceKm'] ?? 0) +
          double.parse(_distanceCovered.toStringAsFixed(2));

      if (!existingBadges.contains('first_walk')) newBadges.add('first_walk');
      if (totalKm >= 5 && !existingBadges.contains('5km_club')) newBadges.add('5km_club');
      if (totalKm >= 10 && !existingBadges.contains('10km_club')) newBadges.add('10km_club');
      if (totalKm >= 50 && !existingBadges.contains('50km_club')) newBadges.add('50km_club');
      if (totalKm >= 100 && !existingBadges.contains('100km_club')) newBadges.add('100km_club');
      if (currentStreak >= 3 && !existingBadges.contains('streak_3')) newBadges.add('streak_3');
      if (currentStreak >= 7 && !existingBadges.contains('streak_7')) newBadges.add('streak_7');

      await userRef.update({
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'badges': FieldValue.arrayUnion([...existingBadges, ...newBadges]),
      });

      _earnedBadges = newBadges;
      _currentStreak = currentStreak;
    } catch (e) {
      debugPrint('Hata: $e');
    }

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Yürüyüş Kaydedildi! 🎉',
            style: TextStyle(color: kInk, fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          SummaryRow(label: 'Mesafe',
              value: '${_distanceCovered.toStringAsFixed(2)} km'),
          SummaryRow(label: 'Süre', value: _elapsedTime),
          SummaryRow(label: 'Ort. Hız',
              value: '${_currentSpeed.toStringAsFixed(1)} km/h'),
          SummaryRow(label: 'Kalori',
              value: '${_calories.toStringAsFixed(0)} kcal'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: kGreenPale,
                borderRadius: BorderRadius.circular(10)),
            child: const Row(children: [
              Text('✅', style: TextStyle(fontSize: 16)),
              SizedBox(width: 8),
              Text('Aktivite kaydedildi!',
                  style: TextStyle(color: kGreen,
                      fontWeight: FontWeight.w600, fontSize: 13)),
            ]),
          ),
          if (_currentStreak > 1) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: kEarthPale,
                  borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Text('🔥', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text('$_currentStreak günlük seri!',
                    style: const TextStyle(color: kEarth,
                        fontWeight: FontWeight.w600, fontSize: 13)),
              ]),
            ),
          ],
          if (_earnedBadges.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Text('🏅', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  'Yeni rozet: ${_earnedBadges.map(_badgeName).join(', ')}',
                  style: const TextStyle(color: Color(0xFFF57F17),
                      fontWeight: FontWeight.w600, fontSize: 13))),
              ]),
            ),
          ],
        ]),
        actions: [TextButton(
          onPressed: () {
            Navigator.pop(context);
            Navigator.pop(context);
            Navigator.pop(context);
            Navigator.pop(context);
          },
          child: const Text('Ana Sayfaya Dön',
              style: TextStyle(color: kGreen, fontWeight: FontWeight.bold)),
        )],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: _currentPosition ??
                LatLng(widget.latitude, widget.longitude),
            initialZoom: 15,
          ),
          children: [
            TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.routewalk.app'),
            if (widget.routePoints.isNotEmpty)
              PolylineLayer(polylines: [
                Polyline(points: widget.routePoints, strokeWidth: 4,
                    color: kGreen.withOpacity(0.3)),
              ]),
            if (_trackedPoints.length > 1)
              PolylineLayer(polylines: [
                Polyline(points: _trackedPoints, strokeWidth: 4,
                    color: kEarth),
              ]),
            if (_currentPosition != null)
              MarkerLayer(markers: [
                Marker(
                  point: _currentPosition!,
                  width: 44, height: 44,
                  child: Container(
                    decoration: BoxDecoration(color: kGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3)),
                    child: const Icon(Icons.directions_walk,
                        color: Colors.white, size: 22),
                  ),
                ),
              ]),
          ],
        ),

        if (_loadingStory)
          Positioned(top: 48, left: 16, right: 16,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: kCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kBorder),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),
                      blurRadius: 12, offset: const Offset(0, 4))]),
              child: const Row(children: [
                SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(color: kGreen, strokeWidth: 2)),
                SizedBox(width: 10),
                Text('Bölge hikayesi yükleniyor...',
                    style: TextStyle(color: kMuted, fontSize: 13)),
              ]),
            ),
          ),

        if (_currentStory != null && !_loadingStory)
          Positioned(top: 48, left: 16, right: 16,
            child: GestureDetector(
              onTap: () => setState(() => _currentStory = null),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: kCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kGreen.withOpacity(0.3)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1),
                        blurRadius: 12, offset: const Offset(0, 4))]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('📖', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_currentStory!['place'],
                        style: const TextStyle(color: kGreen,
                            fontWeight: FontWeight.bold, fontSize: 14))),
                    const Icon(Icons.close, color: kMuted, size: 18),
                  ]),
                  const SizedBox(height: 8),
                  Text(_currentStory!['story'],
                      style: const TextStyle(color: kInk, fontSize: 13, height: 1.5)),
                ]),
              ),
            ),
          ),

        Positioned(bottom: 0, left: 0, right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1),
                  blurRadius: 20, offset: const Offset(0, -4))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 36, height: 4,
                  decoration: BoxDecoration(color: kBorder,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progress, backgroundColor: kBg,
                  valueColor: const AlwaysStoppedAnimation<Color>(kGreen),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${_distanceCovered.toStringAsFixed(2)} km',
                    style: const TextStyle(color: kMuted, fontSize: 12)),
                Text('${_totalDistance.toStringAsFixed(1)} km',
                    style: const TextStyle(color: kMuted, fontSize: 12)),
              ]),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                MetricCard(value: _elapsedTime, label: 'SÜRE', icon: Icons.timer),
                MetricCard(value: _currentSpeed.toStringAsFixed(1),
                    label: 'KM/S', icon: Icons.speed),
                MetricCard(
                    value: (_totalDistance - _distanceCovered)
                        .clamp(0, _totalDistance).toStringAsFixed(2),
                    label: 'KALAN', icon: Icons.flag),
              ]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                MetricCard(
                    value: _calories.toStringAsFixed(0),
                    label: 'KALORİ', icon: Icons.local_fire_department),
                MetricCard(
                    value: _pace > 0 ? _pace.toStringAsFixed(1) : '--',
                    label: 'DK/KM', icon: Icons.speed_outlined),
                MetricCard(
                    value: _distanceCovered.toStringAsFixed(2),
                    label: 'KM', icon: Icons.straighten),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _togglePause,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kGreen),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(_isPaused ? '▶ Devam Et' : '⏸ Duraklat',
                        style: const TextStyle(color: kGreen,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _fetchStory(),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kEarth),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('📖 Hikaye',
                        style: TextStyle(color: kEarth,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _stopActivity,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE74C3C),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('■  Yürüyüşü Bitir',
                      style: TextStyle(color: Colors.white,
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}