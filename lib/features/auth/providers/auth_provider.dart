import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/app_user.dart';
import '../../../services/auth_service.dart';
import '../../../services/firebase_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final firebaseServiceProvider =
    Provider<FirebaseService>((ref) => FirebaseService());

// Firebase Auth stream
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// Firestore'daki AppUser stream
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authAsync = ref.watch(authStateProvider);
  return authAsync.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.read(firebaseServiceProvider).watchUser(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});