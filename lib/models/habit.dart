import 'package:cloud_firestore/cloud_firestore.dart';

class Habit {
  final String id;
  final String ownerId;
  final String partnerId;
  final String title;
  final String description;
  final int myStreak;
  final int partnerStreak;
  final DateTime? myLastProofDate;
  final DateTime? partnerLastProofDate;
  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.ownerId,
    required this.partnerId,
    required this.title,
    this.description = '',
    this.myStreak = 0,
    this.partnerStreak = 0,
    this.myLastProofDate,
    this.partnerLastProofDate,
    required this.createdAt,
  });

  bool get provedToday {
    if (myLastProofDate == null) return false;
    final now = DateTime.now();
    final last = myLastProofDate!;
    return last.year == now.year &&
        last.month == now.month &&
        last.day == now.day;
  }

  factory Habit.fromMap(String id, Map<String, dynamic> map) {
    return Habit(
      id: id,
      ownerId: map['ownerId'] as String,
      partnerId: map['partnerId'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      myStreak: map['myStreak'] as int? ?? 0,
      partnerStreak: map['partnerStreak'] as int? ?? 0,
      myLastProofDate: (map['myLastProofDate'] as Timestamp?)?.toDate(),
      partnerLastProofDate:
          (map['partnerLastProofDate'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'ownerId': ownerId,
    'partnerId': partnerId,
    'title': title,
    'description': description,
    'myStreak': myStreak,
    'partnerStreak': partnerStreak,
    'myLastProofDate':
        myLastProofDate != null ? Timestamp.fromDate(myLastProofDate!) : null,
    'partnerLastProofDate': partnerLastProofDate != null
        ? Timestamp.fromDate(partnerLastProofDate!)
        : null,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}