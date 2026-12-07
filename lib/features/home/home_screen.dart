import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final history = ref.watch(quizHistoryProvider);
    final unreadCount =
        ref.watch(notificationsProvider).where((n) => !n.isRead).length;

    return FigmaScaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Xin chào, ${profile.name.split(' ').last} 👋',
                      style: const TextStyle(
                          fontSize: 23, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mục tiêu: ${profile.goal}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => context.push('/global-search'),
                style: IconButton.styleFrom(backgroundColor: AppTheme.cardDark),
                icon: const Icon(Icons.search_rounded, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Stack(
                children: [
                  IconButton(
                    onPressed: () => context.push('/notifications'),
                    style:
                        IconButton.styleFrom(backgroundColor: AppTheme.cardDark),
                    icon: const Icon(Icons.notifications_none_rounded,
                        color: AppTheme.accentAmber),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppTheme.accentRose,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Card tiến độ tuần
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderDark),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Điểm trung bình tuần này',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                    Text('8.5 / 10',
                        style: TextStyle(
                            color: AppTheme.primaryPurple,
                            fontWeight: FontWeight.w800,
                            fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    value: 0.85,
                    minHeight: 8,
                    backgroundColor: AppTheme.borderDark,
                    color: AppTheme.primaryPurple,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Đã hoàn thành ${history.length + 12} bài quiz • Chuỗi 12 ngày streak 🔥',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Hàng 4 phím tắt công cụ trên Figma
          Row(
            children: [
              _MiniToolTile(
                icon: Icons.auto_awesome,
                label: 'AI Quiz',
                color: AppTheme.primaryPurple,
                onTap: () => context.push('/ai-generator'),
              ),
              const SizedBox(width: 10),
              _MiniToolTile(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'AI Tutor',
                color: AppTheme.accentTeal,
                onTap: () => context.push('/ai-chat'),
              ),
              const SizedBox(width: 10),
              _MiniToolTile(
                icon: Icons.timer_outlined,
                label: 'Tập trung',
                color: AppTheme.accentBlue,
                onTap: () => context.push('/pomodoro'),
              ),
              const SizedBox(width: 10),
              _MiniToolTile(
                icon: Icons.translate_rounded,
                label: 'Từ vựng',
                color: AppTheme.accentAmber,
                onTap: () => context.push('/vocab'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          const Text('Hành động nhanh',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          FigmaSectionCard(
            badge: 'AI Studio',
            title: 'Tạo câu hỏi AI từ ghi chú',
            subtitle: 'Chọn ghi chú, tùy chỉnh 5–10 câu, độ khó & streaming',
            trailing:
                const Icon(Icons.auto_awesome, color: AppTheme.primaryPurple),
            onTap: () => context.push('/ai-generator'),
          ),
          const SizedBox(height: 10),
          FigmaSectionCard(
            badge: 'Kế hoạch & Lịch tuần',
            badgeColor: AppTheme.accentTeal,
            title: 'Nhiệm vụ hôm nay & Lịch học tuần',
            subtitle: 'Quản lý mục tiêu học tập và tiến độ từng ngày',
            trailing:
                const Icon(Icons.calendar_today_rounded, color: AppTheme.accentTeal),
            onTap: () => context.push('/tasks'),
          ),
          const SizedBox(height: 10),
          FigmaSectionCard(
            badge: 'Ôn tập chủ động',
            badgeColor: AppTheme.accentBlue,
            title: 'Bộ thẻ Flashcard & AI Study Summary',
            subtitle: 'Lật thẻ ghi nhớ 3D và tóm tắt nhanh chương học',
            trailing:
                const Icon(Icons.style_rounded, color: AppTheme.accentBlue),
            onTap: () => context.push('/flashcards'),
          ),
          const SizedBox(height: 20),
          FigmaPrimaryButton(
            label: 'Tạo bài trắc nghiệm AI',
            icon: Icons.bolt_rounded,
            onPressed: () => context.push('/ai-generator'),
          ),
        ],
      ),
    );
  }
}

class _MiniToolTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MiniToolTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderDark),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
