import 'package:flutter/material.dart';
import '../../../models/habit.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onSendProof;

  const HabitCard({super.key, required this.habit, required this.onSendProof});

  @override
  Widget build(BuildContext context) {
    final proved = habit.provedToday;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık + badge
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      if (habit.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            habit.description,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _StatusBadge(proved: proved),
              ],
            ),

            const SizedBox(height: 14),

            // Streak kutucukları
            Row(
              children: [
                Expanded(
                  child: _StreakBox(
                    label: 'Benim serim',
                    streak: habit.myStreak,
                    bgColor: const Color(0xFFEDE9FE),
                    textColor: const Color(0xFF7C3AED),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StreakBox(
                    label: 'Partner',
                    streak: habit.partnerStreak,
                    bgColor: const Color(0xFFFFF7ED),
                    textColor: const Color(0xFFEA580C),
                  ),
                ),
              ],
            ),

            // Progress bar (haftalık ilerleme simülasyonu)
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Bu hafta', style: TextStyle(fontSize: 11, color: Colors.grey)),
                const Spacer(),
                Text(
                  proved ? '${((habit.myStreak % 7) / 7 * 100).toInt()}%' : 'Bekliyor',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF7C3AED), fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: proved ? (habit.myStreak % 7) / 7 : 0,
                backgroundColor: const Color(0xFFEDE9FE),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF7C3AED)),
                minHeight: 5,
              ),
            ),

            // Kanıt butonu
            if (!proved) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onSendProof,
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: const Text('Kanıt Gönder', style: TextStyle(fontWeight: FontWeight.w600)),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool proved;
  const _StatusBadge({required this.proved});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: proved ? const Color(0xFFF0FDF4) : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: proved ? const Color(0xFFBBF7D0) : const Color(0xFFFED7AA),
        ),
      ),
      child: Text(
        proved ? '✓ Tamamlandı' : '⏳ Bekliyor',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: proved ? const Color(0xFF15803D) : const Color(0xFFC2410C),
        ),
      ),
    );
  }
}

class _StreakBox extends StatelessWidget {
  final String label;
  final int streak;
  final Color bgColor;
  final Color textColor;

  const _StreakBox({
    required this.label,
    required this.streak,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🔥 $streak',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}