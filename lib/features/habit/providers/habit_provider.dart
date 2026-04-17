import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/habit.dart';
import '../../../services/firebase_service.dart';
import '../../auth/providers/auth_provider.dart';

final habitsProvider = StreamProvider<List<Habit>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || !user.hasPartner) return Stream.value([]);
  return ref.read(firebaseServiceProvider).watchHabits(user.uid, user.partnerId!);
});