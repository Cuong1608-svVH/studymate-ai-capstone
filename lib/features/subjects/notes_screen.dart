import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/repositories/study_repository.dart';

class NotesScreen extends ConsumerStatefulWidget {
  final String? subjectId;
  const NotesScreen({super.key, this.subjectId});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  void _showNewNoteModal() {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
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
            const Text('Tạo ghi chú mới',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(hintText: 'Tiêu đề bài học...'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                  hintText: 'Nhập nội dung kiến thức để AI tạo câu hỏi...'),
            ),
            const SizedBox(height: 16),
            FigmaPrimaryButton(
              label: 'Lưu ghi chú (Offline-First)',
              color: AppTheme.accentTeal,
              onPressed: () {
                if (titleCtrl.text.isNotEmpty && contentCtrl.text.isNotEmpty) {
                  ref.read(studyRepositoryProvider).addNote(
                        widget.subjectId ?? 'py',
                        'Lập trình Python',
                        titleCtrl.text.trim(),
                        contentCtrl.text.trim(),
                      );
                  setState(() {});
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
    final notes = ref.watch(studyRepositoryProvider).getNotes(widget.subjectId);

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: const Text('Ghi chú môn học')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ...notes.map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FigmaSectionCard(
                badge: note.isSynced ? 'Đã đồng bộ' : 'Chờ đồng bộ Offline',
                badgeColor:
                    note.isSynced ? AppTheme.accentTeal : AppTheme.accentAmber,
                title: note.title,
                subtitle: note.content,
                onTap: () => context.push('/ai-generator', extra: note),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (notes.isNotEmpty)
            FigmaPrimaryButton(
              label: 'Tạo câu hỏi trắc nghiệm AI',
              icon: Icons.auto_awesome,
              onPressed: () => context.push('/ai-generator', extra: notes.first),
            ),
          const SizedBox(height: 10),
          FigmaPrimaryButton(
            label: 'Tạo ghi chú mới',
            color: AppTheme.cardDark,
            onPressed: _showNewNoteModal,
          ),
        ],
      ),
    );
  }
}
