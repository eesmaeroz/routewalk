import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  bool _editMode = false;
  final _weightController = TextEditingController();
  final _ageController = TextEditingController();
  final _weeklyGoalController = TextEditingController();
  bool _isSaving = false;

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

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .set({
        'weight': double.tryParse(_weightController.text) ?? 70,
        'age': int.tryParse(_ageController.text) ?? 25,
        'weeklyGoalKm': double.tryParse(_weeklyGoalController.text) ?? 20,
      }, SetOptions(merge: true));
      setState(() => _editMode = false);
    } catch (e) {
      debugPrint('Profil kaydedilemedi: $e');
    }
    setState(() => _isSaving = false);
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
              Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: kCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kBorder)),
                    child: const Icon(Icons.arrow_back_ios_new,
                        size: 16, color: kInk),
                  ),
                ),
                const SizedBox(width: 16),
                const Text('Profilim',
                    style: TextStyle(color: kInk, fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _editMode = !_editMode),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _editMode ? kEarthPale : kGreenPale,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(_editMode ? 'İptal' : 'Düzenle',
                        style: TextStyle(
                            color: _editMode ? kEarth : kGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              // Profil kartı
              Container(
                width: double.infinity, padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: kGreen,
                    borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle),
                    child: Center(child: Text(
                      (user?.displayName ?? user?.email ?? 'G')[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white,
                          fontSize: 28, fontWeight: FontWeight.bold),
                    )),
                  ),
                  const SizedBox(width: 16),
                  Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.displayName ?? 'Gezgin',
                            style: const TextStyle(color: Colors.white,
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(user?.email ?? '',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13)),
                      ]),
                ]),
              ),
              const SizedBox(height: 20),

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
                  final longestStreak = data?['longestStreak'] ?? 0;
                  final badges =
                      List<String>.from(data?['badges'] ?? []);
                  final weight = data?['weight'] ?? 70;
                  final age = data?['age'] ?? 25;
                  final weeklyGoal = data?['weeklyGoalKm'] ?? 20;

                  if (_editMode && _weightController.text.isEmpty) {
                    _weightController.text = weight.toString();
                    _ageController.text = age.toString();
                    _weeklyGoalController.text = weeklyGoal.toString();
                  }

                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                    // Düzenleme modu
                    if (_editMode) ...[
                      const Text('Bilgilerini Güncelle',
                          style: TextStyle(color: kInk, fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _EditField(
                          controller: _weightController,
                          label: 'Kilo (kg)',
                          icon: Icons.monitor_weight_outlined,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _EditField(
                          controller: _ageController,
                          label: 'Yaş',
                          icon: Icons.cake_outlined,
                        )),
                      ]),
                      const SizedBox(height: 12),
                      _EditField(
                        controller: _weeklyGoalController,
                        label: 'Haftalık Hedef (km)',
                        icon: Icons.flag_outlined,
                      ),
                      const SizedBox(height: 16),
                      GreenButton(
                        label: 'Kaydet',
                        isLoading: _isSaving,
                        onPressed: _saveProfile,
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Kişisel bilgiler
                    if (!_editMode) ...[
                      Row(children: [
                        Expanded(child: _InfoCard(
                          icon: Icons.monitor_weight_outlined,
                          label: 'Kilo',
                          value: '$weight kg',
                          color: kGreenPale,
                          iconColor: kGreen,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _InfoCard(
                          icon: Icons.cake_outlined,
                          label: 'Yaş',
                          value: '$age',
                          color: kEarthPale,
                          iconColor: kEarth,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _InfoCard(
                          icon: Icons.flag_outlined,
                          label: 'Haftalık Hedef',
                          value: '$weeklyGoal km',
                          color: kGreenPale,
                          iconColor: kGreen,
                        )),
                      ]),
                      const SizedBox(height: 16),
                    ],

                    // İstatistikler
                    Row(children: [
                      Expanded(child: StatCard(icon: Icons.straighten,
                          value: '$totalKm', label: 'Toplam km',
                          color: kGreenPale, iconColor: kGreen)),
                      const SizedBox(width: 12),
                      Expanded(child: StatCard(icon: Icons.directions_walk,
                          value: '$totalActivities', label: 'Aktivite',
                          color: kEarthPale, iconColor: kEarth)),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: StatCard(
                          icon: Icons.local_fire_department,
                          value: '$streak 🔥', label: 'Güncel Seri',
                          color: kEarthPale, iconColor: kEarth)),
                      const SizedBox(width: 12),
                      Expanded(child: StatCard(icon: Icons.emoji_events,
                          value: '$longestStreak', label: 'En Uzun Seri',
                          color: kGreenPale, iconColor: kGreen)),
                    ]),

                    // Haftalık hedef progress
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: kCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: kBorder)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                          const Text('Haftalık Hedef',
                              style: TextStyle(color: kInk,
                                  fontWeight: FontWeight.bold)),
                          Text('${totalKm} / $weeklyGoal km',
                              style: const TextStyle(
                                  color: kMuted, fontSize: 13)),
                        ]),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (double.parse(totalKm) / weeklyGoal)
                                .clamp(0.0, 1.0),
                            backgroundColor: kBg,
                            valueColor: AlwaysStoppedAnimation<Color>(kGreen),
                            minHeight: 8,
                          ),
                        ),
                      ]),
                    ),

                    // Rozetler
                    if (badges.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text('Rozetlerim',
                          style: TextStyle(color: kInk, fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: badges.map((badge) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: kGreenPale,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: kBorder)),
                          child: Text(_badgeName(badge),
                              style: const TextStyle(color: kGreen,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        )).toList(),
                      ),
                    ],

                    // Son aktiviteler
                    const SizedBox(height: 24),
                    const Text('Son Aktiviteler',
                        style: TextStyle(color: kInk, fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('activities')
                          .where('userId', isEqualTo: user?.uid)
                          .orderBy('createdAt', descending: true)
                          .limit(5).snapshots(),
                      builder: (context, actSnap) {
                        if (!actSnap.hasData) {
                          return const Center(
                              child: CircularProgressIndicator(
                                  color: kGreen));
                        }
                        final docs = actSnap.data!.docs;
                        if (docs.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: kCard,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: kBorder)),
                            child: const Text('Henüz aktivite yok.',
                                style: TextStyle(color: kMuted)),
                          );
                        }
                        return Column(
                          children: docs.map((doc) {
                            final d =
                                doc.data() as Map<String, dynamic>;
                            final km =
                                (d['distanceKm'] ?? 0).toStringAsFixed(2);
                            final title = d['title'] ?? '';
                            final secs = d['durationSeconds'] ?? 0;
                            final mins = (secs / 60).round();
                            final calories = d['calories'] ?? '--';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: kCard,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: kBorder)),
                              child: Row(children: [
                                Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(color: kGreenPale,
                                      borderRadius:
                                          BorderRadius.circular(10)),
                                  child: const Icon(Icons.directions_walk,
                                      color: kGreen, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(title,
                                      style: const TextStyle(color: kInk,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14)),
                                  Text(
                                      '$km km · $mins dk · $calories kcal',
                                      style: const TextStyle(
                                          color: kMuted, fontSize: 12)),
                                ])),
                              ]),
                            );
                          }).toList(),
                        );
                      },
                    ),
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

class _EditField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  const _EditField({
    required this.controller,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: kInk),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kMuted),
        filled: true,
        fillColor: kCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kGreen, width: 2),
        ),
        prefixIcon: Icon(icon, color: kMuted, size: 20),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color iconColor;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: kInk,
            fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: kMuted, fontSize: 11)),
      ]),
    );
  }
}