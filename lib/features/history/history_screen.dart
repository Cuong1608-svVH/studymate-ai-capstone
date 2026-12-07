import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

// Frames Figma: Thống kê học tập, Phân tích theo môn & Thành tích học tập
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(quizHistoryProvider);
    final subjects = ref.watch(subjectsProvider);

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Thống kê & Thành tích',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          const FigmaHeroBanner(
            badge: 'Danh hiệu hiện tại',
            title: 'Học giả triển vọng 🏆',
            subtitle: '12 ngày streak • 18 bộ quiz hoàn thành • 85% chính xác',
          ),
          const SizedBox(height: 18),
          const Text('Phân tích theo môn học',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...subjects.map((sub) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderDark),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(sub.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          Text('${(sub.mastery * 100).round()}%',
                              style: const TextStyle(
                                  color: AppTheme.accentBlue,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: sub.mastery,
                          minHeight: 6,
                          backgroundColor: AppTheme.borderDark,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 14),
          const Text('Lịch sử làm bài gần đây',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (history.isEmpty)
            const FigmaSectionCard(
              title: 'Chưa có bài kiểm tra mới trong phiên này',
              subtitle: 'Hãy tạo một bộ câu hỏi AI và hoàn thành bài quiz để lưu tại đây.',
            )
          else
            ...history.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FigmaSectionCard(
                    badge: '${item.subjectName} • Đã lưu Offline',
                    badgeColor: AppTheme.accentTeal,
                    title: item.quizTitle,
                    subtitle:
                        'Điểm số: ${item.score}/${item.totalQuestions} • ${item.durationSeconds}s',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/quiz-result/${item.id}'),
                  ),
                )),
        ],
      ),
    );
  }
}
