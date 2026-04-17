import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/app_user.dart';
import '../models/habit.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // Kullanıcı ilk girişte Firestore'a kaydedilir
  Future<void> createUserIfNotExists(User firebaseUser) async {
    final doc = _db.collection('users').doc(firebaseUser.uid);
    final snapshot = await doc.get();

    if (!snapshot.exists) {
      final partnerCode = _uuid.v4().substring(0, 6).toUpperCase();
      final appUser = AppUser(
        uid: firebaseUser.uid,
        displayName: firebaseUser.displayName ?? 'Kullanıcı',
        email: firebaseUser.email ?? '',
        photoUrl: firebaseUser.photoURL,
        partnerCode: partnerCode,
      );
      await doc.set(appUser.toMap());
    }
  }

  // Kullanıcıyı dinle (Stream — değişince otomatik güncellenir)
  Stream<AppUser?> watchUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((snap) {
      if (!snap.exists) return null;
      return AppUser.fromMap(snap.data()!);
    });
  }

 Future<String?> connectPartner({
  required String myUid,
  required String partnerCode,
}) async {
  try {
    debugPrint('Aranıyor: $partnerCode, myUid: $myUid');

    final query = await _db
        .collection('users')
        .where('partnerCode', isEqualTo: partnerCode.toUpperCase())
        .limit(1)
        .get();

    debugPrint('Bulunan doküman sayısı: ${query.docs.length}');

    if (query.docs.isEmpty) return 'Kod bulunamadı: $partnerCode';

    final partnerDoc = query.docs.first;
    final partnerId = partnerDoc.id;

    debugPrint('Partner bulundu: $partnerId');

    if (partnerId == myUid) return 'Kendi kodunu giremezsin!';

    final batch = _db.batch();
    batch.update(_db.collection('users').doc(myUid), {'partnerId': partnerId});
    batch.update(_db.collection('users').doc(partnerId), {'partnerId': myUid});
    await batch.commit();

    // Benim bilgilerimi al
    final myDoc = await _db.collection('users').doc(myUid).get();
    final myName = myDoc.data()?['displayName'] ?? 'Biri';

    // Karşı tarafa bildirim gönder
    await sendConnectionNotification(
      toUid: partnerId,
      fromName: myName,
      isConnecting: true,
    );

    debugPrint('Bağlantı kuruldu!');
    return null;
  } catch (e) {
    debugPrint('HATA: $e');
    return 'Hata: $e';
  }
}
  // Habit oluşturma
  Future<void> createHabit({
    required String ownerId,
    required String partnerId,
    required String title,
    required String description,
  }) async {
    final ref = _db.collection('habits').doc();
    final habit = Habit(
      id: ref.id,
      ownerId: ownerId,
      partnerId: partnerId,
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );
    await ref.set(habit.toMap());
  }

  // Kullanıcının habitlerini dinle
  Stream<List<Habit>> watchHabits(String uid, String partnerId) {
    return _db
        .collection('habits')
        .where('ownerId', isEqualTo: uid)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Habit.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> disconnectPartner(String myUid, String partnerId) async {
  final myDoc = await _db.collection('users').doc(myUid).get();
  final myName = myDoc.data()?['displayName'] ?? 'Biri';

  final batch = _db.batch();
  batch.update(_db.collection('users').doc(myUid), {
    'partnerId': FieldValue.delete(),
  });
  batch.update(_db.collection('users').doc(partnerId), {
    'partnerId': FieldValue.delete(),
  });
  await batch.commit();

  await sendConnectionNotification(
    toUid: partnerId,
    fromName: myName,
    isConnecting: false,
  );
}

Future<void> sendConnectionNotification({
  required String toUid,
  required String fromName,
  required bool isConnecting,
}) async {
  await _db.collection('notifications').add({
    'toUid': toUid,
    'message': isConnecting
        ? '$fromName ile bağlantı kuruldu! 🤝'
        : '$fromName bağlantıyı kesti.',
    'isRead': false,
    'createdAt': Timestamp.now(),
  });
}

Stream<List<Map<String, dynamic>>> watchNotifications(String uid) {
  return _db
      .collection('notifications')
      .where('toUid', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => {...doc.data(), 'id': doc.id})
          .toList());
}

Future<void> clearNotifications(String uid) async {
  final batch = _db.batch();
  final snap = await _db.collection('notifications').where('toUid', isEqualTo: uid).get();
  for (final doc in snap.docs) {
    batch.delete(doc.reference);
  }
  await batch.commit();
}

Future<void> deleteAccount(String uid) async {
  // Önce kullanıcının habitlerini sil
  final habits = await _db.collection('habits').where('ownerId', isEqualTo: uid).get();
  final batch = _db.batch();
  for (final doc in habits.docs) {
    batch.delete(doc.reference);
  }

  // Bildirimleri sil
  final notifs = await _db.collection('notifications').where('toUid', isEqualTo: uid).get();
  for (final doc in notifs.docs) {
    batch.delete(doc.reference);
  }

  // Partner varsa bağlantıyı kes
  final userDoc = await _db.collection('users').doc(uid).get();
  final partnerId = userDoc.data()?['partnerId'];
  if (partnerId != null) {
    batch.update(_db.collection('users').doc(partnerId), {'partnerId': FieldValue.delete()});
  }

  // Kullanıcı dokümanını sil
  batch.delete(_db.collection('users').doc(uid));
  await batch.commit();

  // Firebase Auth'dan sil
  await FirebaseAuth.instance.currentUser?.delete();
}
}