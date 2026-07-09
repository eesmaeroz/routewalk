class Activity {
  final String id;
  final String userId;
  final String title;
  final double distanceKm;
  final int durationSeconds;
  final double avgSpeedKmh;
  final DateTime createdAt;

  Activity({
    required this.id,
    required this.userId,
    required this.title,
    required this.distanceKm,
    required this.durationSeconds,
    required this.avgSpeedKmh,
    required this.createdAt,
  });

  String get formattedDuration {
    final h = durationSeconds ~/ 3600;
    final m = (durationSeconds % 3600) ~/ 60;
    if (h > 0) return '${h}s ${m}dk';
    return '${m}dk';
  }
}