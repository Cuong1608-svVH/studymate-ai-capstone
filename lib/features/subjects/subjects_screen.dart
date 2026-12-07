import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';
import '../../domain/models/study_models.dart';

class SubjectsScreen extends ConsumerStatefulWidget {
  const SubjectsScreen({super.key});

  @override
  ConsumerState<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends ConsumerState<SubjectsScreen> {
  String _query = '';

  void _showAddSubjectSheet() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Thêm môn học mới',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(hintText: 'Tên môn học...'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(hintText: 'Mô tả học phần...'),
            ),
            const SizedBox(height: 16),
            FigmaPrimaryButton(
              label: 'Lưu môn học',
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  ref.read(subjectsProvider.notifier).addSubject(
                        nameCtrl.text.trim(),
                        descCtrl.text.trim().isEmpty
                            ? 'Tài liệu môn học & bộ câu hỏi AI'
                            : descCtrl.text.trim(),
                      );
                  Navigator.pop(ctx);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref
        .watch(subjectsProvider)
        .where((s) => s.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Môn học của tôi',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Quản lý tài liệu học tập theo từng học phần',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Tìm kiếm môn học...',
              prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          ...subjects.map((sub) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSectionCard(
                  badge: 'Học phần',
                  badgeColor: AppTheme.accentBlue,
                  title: sub.name,
                  subtitle: sub.progressText,
                  trailing: const Icon(Icons.chevron_right,
                      color: AppTheme.textSecondary),
                  onTap: () => context.push('/subject-detail/${sub.id}'),
                ),
              )),
          const SizedBox(height: 12),
          FigmaPrimaryButton(
            label: 'Thêm môn học / tạo ghi chú',
            icon: Icons.add,
            onPressed: _showAddSubjectSheet,
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Chi tiết môn học (màu xanh dương Sky)
class SubjectDetailScreen extends ConsumerWidget {
  final SubjectModel subject;
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref
        .watch(notesProvider)
        .where((n) => n.subjectId == subject.id)
        .toList();

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      appBar: AppBar(title: Text('Chi tiết môn ${subject.name}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: 'Tổng quan học phần',
            title: subject.name,
            subtitle: subject.description,
            color: AppTheme.accentBlue,
          ),
          const SizedBox(height: 14),
          FigmaSectionCard(
            badge: 'Tiến độ hoàn thành',
            badgeColor: AppTheme.accentBlue,
            title: '${(subject.mastery * 100).round()}% mục tiêu học phần',
            subtitle: subject.progressText,
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Danh sách bài học (${notes.length})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              TextButton.icon(
                onPressed: () =>
                    context.push('/note-editor?subjectId=${subject.id}'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Thêm bài'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (notes.isEmpty)
            const FigmaSectionCard(
              title: 'Chưa có ghi chú nào',
              subtitle: 'Bấm "Thêm bài" để tạo ghi chú đầu tiên cho môn học này.',
            )
          else
            ...notes.map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FigmaSectionCard(
                    badge: n.isSynced ? 'Đã đồng bộ' : 'Lưu Offline',
                    badgeColor:
                        n.isSynced ? AppTheme.accentTeal : AppTheme.accentAmber,
                    title: n.title,
                    subtitle: n.keyTakeaway,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/note-detail/${n.id}'),
                  ),
                )),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: 'Ôn tập môn học này với AI',
            color: AppTheme.accentBlue,
            icon: Icons.auto_awesome,
            onPressed: () => context.push(
              notes.isNotEmpty
                  ? '/ai-generator?noteId=${notes.first.id}'
                  : '/ai-generator',
            ),
          ),
        ],
      ),
    );
  }
}
