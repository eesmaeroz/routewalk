import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/widgets.dart';

class SocialScreen extends StatefulWidget {
  const SocialScreen({super.key});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final user = FirebaseAuth.instance.currentUser;
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _isSearching = true);
    try {
      final results = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isGreaterThanOrEqualTo: query)
          .where('email', isLessThan: '${query}z')
          .limit(10)
          .get();

      setState(() {
        _searchResults = results.docs
            .where((doc) => doc.id != user?.uid)
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList();
      });
    } catch (e) {
      debugPrint('Arama hatası: $e');
    }
    setState(() => _isSearching = false);
  }

  Future<void> _sendFriendRequest(String targetUserId) async {
    try {
      await FirebaseFirestore.instance
          .collection('friendRequests')
          .add({
        'fromUserId': user?.uid,
        'fromUserName': user?.displayName ?? user?.email,
        'toUserId': targetUserId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Arkadaşlık isteği gönderildi!'),
            backgroundColor: kGreen,
          ),
        );
      }
    } catch (e) {
      debugPrint('İstek gönderilemedi: $e');
    }
  }

  Future<void> _acceptRequest(String requestId, String fromUserId) async {
    final batch = FirebaseFirestore.instance.batch();

    // İsteği güncelle
    batch.update(
      FirebaseFirestore.instance.collection('friendRequests').doc(requestId),
      {'status': 'accepted'},
    );

    // Karşılıklı arkadaş ekle
    batch.set(
      FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .collection('friends')
          .doc(fromUserId),
      {'addedAt': FieldValue.serverTimestamp()},
    );
    batch.set(
      FirebaseFirestore.instance
          .collection('users')
          .doc(fromUserId)
          .collection('friends')
          .doc(user?.uid),
      {'addedAt': FieldValue.serverTimestamp()},
    );

    await batch.commit();
  }

  Future<void> _rejectRequest(String requestId) async {
    await FirebaseFirestore.instance
        .collection('friendRequests')
        .doc(requestId)
        .update({'status': 'rejected'});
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
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kBorder)),
                    child: const Icon(Icons.arrow_back_ios_new,
                        size: 16, color: kInk),
                  ),
                ),
                const SizedBox(width: 16),
                const Text('Sosyal',
                    style: TextStyle(color: kInk, fontSize: 20,
                        fontWeight: FontWeight.bold)),
              ]),
            ),

            // Tab bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kBorder),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: kGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: kMuted,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold,
                    fontSize: 13),
                tabs: const [
                  Tab(text: 'Ara'),
                  Tab(text: 'İstekler'),
                  Tab(text: 'Arkadaşlar'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // ARAMA
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(children: [
                      TextField(
                        controller: _searchController,
                        style: const TextStyle(color: kInk),
                        onChanged: _searchUsers,
                        decoration: InputDecoration(
                          hintText: 'E-posta ile ara...',
                          hintStyle: const TextStyle(color: kMuted),
                          filled: true,
                          fillColor: kCard,
                          prefixIcon: const Icon(Icons.search, color: kMuted),
                          suffixIcon: _isSearching
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(width: 16, height: 16,
                                      child: CircularProgressIndicator(
                                          color: kGreen, strokeWidth: 2)))
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: kBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: kBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: kGreen, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final u = _searchResults[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: kCard,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: kBorder)),
                              child: Row(children: [
                                Container(
                                  width: 44, height: 44,
                                  decoration: BoxDecoration(
                                      color: kGreenPale,
                                      shape: BoxShape.circle),
                                  child: Center(child: Text(
                                    (u['displayName'] ?? u['email'] ?? '?')[0]
                                        .toUpperCase(),
                                    style: const TextStyle(color: kGreen,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18),
                                  )),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(u['displayName'] ?? 'İsimsiz',
                                      style: const TextStyle(color: kInk,
                                          fontWeight: FontWeight.w600)),
                                  Text(u['email'] ?? '',
                                      style: const TextStyle(
                                          color: kMuted, fontSize: 12)),
                                ])),
                                GestureDetector(
                                  onTap: () => _sendFriendRequest(u['id']),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                        color: kGreenPale,
                                        borderRadius:
                                            BorderRadius.circular(8)),
                                    child: const Text('Ekle',
                                        style: TextStyle(color: kGreen,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13)),
                                  ),
                                ),
                              ]),
                            );
                          },
                        ),
                      ),
                    ]),
                  ),

                  // İSTEKLER
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('friendRequests')
                          .where('toUserId', isEqualTo: user?.uid)
                          .where('status', isEqualTo: 'pending')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator(color: kGreen));
                        }
                        final docs = snapshot.data!.docs;
                        if (docs.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('🤝', style: TextStyle(fontSize: 48)),
                                const SizedBox(height: 16),
                                const Text('Bekleyen istek yok',
                                    style: TextStyle(color: kMuted,
                                        fontSize: 16)),
                              ],
                            ),
                          );
                        }
                        return ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final req =
                                docs[index].data() as Map<String, dynamic>;
                            final reqId = docs[index].id;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: kCard,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: kBorder)),
                              child: Row(children: [
                                Container(
                                  width: 44, height: 44,
                                  decoration: BoxDecoration(
                                      color: kGreenPale,
                                      shape: BoxShape.circle),
                                  child: Center(child: Text(
                                    (req['fromUserName'] ?? '?')[0]
                                        .toUpperCase(),
                                    style: const TextStyle(color: kGreen,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18),
                                  )),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(
                                  req['fromUserName'] ?? 'Bilinmeyen',
                                  style: const TextStyle(color: kInk,
                                      fontWeight: FontWeight.w600),
                                )),
                                Row(children: [
                                  GestureDetector(
                                    onTap: () => _acceptRequest(
                                        reqId, req['fromUserId']),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                          color: kGreenPale,
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: const Text('Kabul',
                                          style: TextStyle(color: kGreen,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => _rejectRequest(reqId),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                          color: kEarthPale,
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: const Text('Reddet',
                                          style: TextStyle(color: kEarth,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13)),
                                    ),
                                  ),
                                ]),
                              ]),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // ARKADAŞLAR
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(user?.uid)
                          .collection('friends')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator(color: kGreen));
                        }
                        final docs = snapshot.data!.docs;
                        if (docs.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('👥', style: TextStyle(fontSize: 48)),
                                const SizedBox(height: 16),
                                const Text('Henüz arkadaş yok',
                                    style: TextStyle(color: kMuted,
                                        fontSize: 16)),
                                const SizedBox(height: 8),
                                const Text('Ara sekmesinden arkadaş ekle',
                                    style: TextStyle(color: kMuted,
                                        fontSize: 13)),
                              ],
                            ),
                          );
                        }
                        return ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final friendId = docs[index].id;
                            return FutureBuilder<DocumentSnapshot>(
                              future: FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(friendId)
                                  .get(),
                              builder: (context, snap) {
                                if (!snap.hasData) return const SizedBox();
                                final friend = snap.data?.data()
                                    as Map<String, dynamic>?;
                                final name = friend?['displayName'] ??
                                    friend?['email'] ?? 'Bilinmeyen';
                                final totalKm = (friend?['totalDistanceKm'] ??
                                        0)
                                    .toStringAsFixed(1);
                                final streak = friend?['currentStreak'] ?? 0;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(color: kCard,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: kBorder)),
                                  child: Row(children: [
                                    Container(
                                      width: 44, height: 44,
                                      decoration: BoxDecoration(
                                          color: kGreenPale,
                                          shape: BoxShape.circle),
                                      child: Center(child: Text(
                                        name[0].toUpperCase(),
                                        style: const TextStyle(color: kGreen,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18),
                                      )),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(name, style: const TextStyle(
                                          color: kInk,
                                          fontWeight: FontWeight.w600)),
                                      Text('$totalKm km · $streak 🔥',
                                          style: const TextStyle(
                                              color: kMuted, fontSize: 12)),
                                    ])),
                                  ]),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}