import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../auth/providers/auth_provider.dart';
import '../../habit/providers/habit_provider.dart';
import '../../habit/widgets/habit_card.dart';
import '../../habit/screens/create_habit_screen.dart';
import '../../camera/screens/camera_screen.dart';
import '../../feed/screens/feed_screen.dart';
import '../../profile/profile_screen.dart';
import '../../notifications/notifications_screen.dart';
import '../../../services/firebase_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _HabitsTab(user: user, habitsAsync: habitsAsync),
          const FeedScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Anasayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library_rounded),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateHabitScreen()),
              ),
              child: const Icon(Icons.add_rounded),
            )
          : null,
    );
  }
}

class _HabitsTab extends ConsumerWidget {
  final dynamic user;
  final AsyncValue habitsAsync;

  const _HabitsTab({required this.user, required this.habitsAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d MMMM', 'tr').format(now);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 160,
          pinned: true,
          backgroundColor: const Color(0xFF7C3AED),
          actions: [
            // Bildirim ikonu
            if (user != null)
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: ref.read(firebaseServiceProvider).watchNotifications(user.uid),
                builder: (context, snapshot) {
                  final unread = (snapshot.data ?? [])
                      .where((n) => !(n['isRead'] as bool? ?? false))
                      .length;
                  return Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                        ),
                      ),
                      if (unread > 0)
                        Positioned(
                          right: 8, top: 8,
                          child: Container(
                            width: 16, height: 16,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '$unread',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              color: const Color(0xFF7C3AED),
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Merhaba, ${user?.displayName?.split(' ').first ?? ''} 👋',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              dateStr,
                              style: const TextStyle(color: Colors.white60, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white24,
                        child: Text(
                          user?.displayName?.isNotEmpty == true
                              ? user!.displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: habitsAsync.when(
              data: (habits) => _StatsBar(habits: habits),
              loading: () => const SizedBox(height: 56),
              error: (_, __) => const SizedBox(height: 56),
            ),
          ),
        ),

        habitsAsync.when(
          loading: () => const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => SliverFillRemaining(
            child: Center(child: Text('Hata: $e')),
          ),
          data: (habits) {
            if (habits.isEmpty) {
              return SliverFillRemaining(child: _EmptyState());
            }
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == habits.length) return const SizedBox(height: 80);
                  final habit = habits[index];
                  return HabitCard(
                    habit: habit,
                    onSendProof: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CameraScreen(habit: habit)),
                    ),
                  );
                },
                childCount: habits.length + 1,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _StatsBar extends StatelessWidget {
  final List habits;
  const _StatsBar({required this.habits});

  @override
  Widget build(BuildContext context) {
    final completedToday = habits.where((h) => h.provedToday).length;
    final maxStreak = habits.isEmpty
        ? 0
        : habits.map((h) => h.myStreak as int).reduce((a, b) => a > b ? a : b);
    final completion = habits.isEmpty ? 0 : ((completedToday / habits.length) * 100).toInt();

    return Container(
      height: 56,
      color: const Color(0xFF7C3AED),
      child: Row(
        children: [
          _StatItem(value: '${habits.length}', label: 'Alışkanlık'),
          _StatDivider(),
          _StatItem(value: '🔥 $maxStreak', label: 'En uzun'),
          _StatDivider(),
          _StatItem(value: '%$completion', label: 'Bu hafta'),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 30, color: Colors.white24);
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FE),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(child: Text('🎯', style: TextStyle(fontSize: 44))),
          ),
          const SizedBox(height: 20),
          const Text('Henüz alışkanlık yok!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
          const SizedBox(height: 8),
          const Text(
            'Sağ alttaki + butonuna bas\nve ilk alışkanlığını ekle.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}