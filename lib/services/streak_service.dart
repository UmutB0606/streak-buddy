class StreakService {
  // Streak artmalı mı? Son kanıt tarihi ile bugünü karşılaştır
  static int calculateNewStreak({
    required int currentStreak,
    required DateTime? lastProofDate,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastProofDate == null) return 1;

    final last = DateTime(lastProofDate.year, lastProofDate.month, lastProofDate.day);
    final diff = today.difference(last).inDays;

    if (diff == 0) return currentStreak; // bugün zaten yapıldı
    if (diff == 1) return currentStreak + 1; // dün yapıldı, streak devam
    return 1; // streak bozuldu, sıfırdan başla
  }

  static bool isStreakBroken(DateTime? lastProofDate) {
    if (lastProofDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = DateTime(lastProofDate.year, lastProofDate.month, lastProofDate.day);
    return today.difference(last).inDays > 1;
  }
}