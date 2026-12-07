import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';
import '../../domain/models/study_models.dart';

// Frame Figma: Thư viện ghi chú
class NotesLibraryScreen extends ConsumerWidget {
  const NotesLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: const Text('Thư viện ghi chú')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const FigmaHeroBanner(
            badge: 'Kho lưu trữ Offline-First',
            title: 'Ghi chú của bạn',
            subtitle: 'Tất cả ghi chú được lưu cục bộ và đồng bộ tự động.',
            color: AppTheme.accentTeal,
            textColor: Colors.black,
          ),
          const SizedBox(height: 16),
          ...notes.map((note) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSectionCard(
                  badge: '${note.subjectName} • ${note.isSynced ? "Synced" : "Offline"}',
                  badgeColor:
                      note.isSynced ? AppTheme.accentTeal : AppTheme.accentAmber,
                  title: note.title,
                  subtitle: note.content,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/note-detail/${note.id}'),
                ),
              )),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: 'Tạo ghi chú mới',
            color: AppTheme.accentTeal,
            textColor: Colors.black,
            icon: Icons.note_add_rounded,
            onPressed: () => context.push('/note-editor'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Chi tiết bài học
class NoteDetailScreen extends ConsumerWidget {
  final NoteModel note;
  const NoteDetailScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentNote = ref
        .watch(notesProvider)
        .firstWhere((n) => n.id == note.id, orElse: () => note);

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      appBar: AppBar(
        title: const Text('Chi tiết bài học'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                context.push('/note-editor?noteId=${currentNote.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.accentRose),
            onPressed: () {
              ref.read(notesProvider.notifier).deleteNote(currentNote.id);
              context.pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: currentNote.subjectName,
            title: currentNote.title,
            subtitle: currentNote.keyTakeaway,
            color: AppTheme.accentBlue,
          ),
          const SizedBox(height: 16),
          FigmaSectionCard(
            badge: 'Nội dung chi tiết',
            badgeColor: AppTheme.accentTeal,
            title: 'Ghi chép bài giảng',
            subtitle: currentNote.content,
          ),
          const SizedBox(height: 12),
          const FigmaSectionCard(
            badge: 'Thời lượng đề xuất',
            badgeColor: AppTheme.accentAmber,
            title: '15 phút ôn tập + 5 câu Quiz AI',
            subtitle: 'Sẵn sàng chuyển đổi thành bộ câu hỏi trắc nghiệm.',
          ),
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: 'Tạo câu hỏi trắc nghiệm AI',
            icon: Icons.auto_awesome,
            onPressed: () =>
                context.push('/ai-generator?noteId=${currentNote.id}'),
          ),
          const SizedBox(height: 10),
          FigmaPrimaryButton(
            label: 'Tóm tắt bằng AI Study Summary',
            color: AppTheme.cardDark,
            onPressed: () => context.push('/ai-summary'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Chỉnh sửa ghi chú nâng cao (màu xanh ngọc Emerald)
class NoteEditorScreen extends ConsumerStatefulWidget {
  final SubjectModel? subject;
  final NoteModel? existingNote;

  const NoteEditorScreen({super.key, this.subject, this.existingNote});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;
  late TextEditingController _takeawayCtrl;
  late String _selectedSubjectId;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existingNote?.title ?? '');
    _contentCtrl =
        TextEditingController(text: widget.existingNote?.content ?? '');
    _takeawayCtrl =
        TextEditingController(text: widget.existingNote?.keyTakeaway ?? '');
    _selectedSubjectId =
        widget.existingNote?.subjectId ?? widget.subject?.id ?? 'py';
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty || _contentCtrl.text.trim().isEmpty) {
      return;
    }
    final subjects = ref.read(subjectsProvider);
    final sub = subjects.firstWhere(
      (s) => s.id == _selectedSubjectId,
      orElse: () => subjects.first,
    );

    if (widget.existingNote != null) {
      ref.read(notesProvider.notifier).updateNote(
            widget.existingNote!.copyWith(
              title: _titleCtrl.text.trim(),
              content: _contentCtrl.text.trim(),
              keyTakeaway: _takeawayCtrl.text.trim().isEmpty
                  ? 'Ý chính đã cập nhật'
                  : _takeawayCtrl.text.trim(),
            ),
          );
    } else {
      ref.read(notesProvider.notifier).addNote(
            subjectId: sub.id,
            subjectName: sub.name,
            title: _titleCtrl.text.trim(),
            content: _contentCtrl.text.trim(),
            keyTakeaway: _takeawayCtrl.text.trim().isEmpty
                ? 'Ghi chú học tập quan trọng'
                : _takeawayCtrl.text.trim(),
          );
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectsProvider);

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(
        title: Text(widget.existingNote != null
            ? 'Chỉnh sửa ghi chú nâng cao'
            : 'Tạo ghi chú mới'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Môn học',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedSubjectId,
            dropdownColor: AppTheme.cardDark,
            items: subjects
                .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedSubjectId = v);
            },
          ),
          const SizedBox(height: 16),
          const Text('Tiêu đề bài học',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _titleCtrl,
            decoration:
                const InputDecoration(hintText: 'Ví dụ: Vòng lặp trong Python'),
          ),
          const SizedBox(height: 16),
          const Text('Ý chính cốt lõi (Key Takeaway)',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _takeawayCtrl,
            decoration: const InputDecoration(
                hintText: 'Tóm tắt 1 câu để AI tạo câu hỏi trọng tâm...'),
          ),
          const SizedBox(height: 16),
          const Text('Nội dung ghi chú chi tiết',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _contentCtrl,
            maxLines: 7,
            decoration: const InputDecoration(
                hintText: 'Nhập nội dung kiến thức bài học...'),
          ),
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: 'Lưu ghi chú (Offline-First)',
            color: AppTheme.accentTeal,
            textColor: Colors.black,
            icon: Icons.save_rounded,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
