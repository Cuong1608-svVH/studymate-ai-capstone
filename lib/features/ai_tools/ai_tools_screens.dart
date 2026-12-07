import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';

// Frame Figma: AI Tutor Chat
class AiTutorChatScreen extends StatefulWidget {
  const AiTutorChatScreen({super.key});

  @override
  State<AiTutorChatScreen> createState() => _AiTutorChatScreenState();
}

class _AiTutorChatScreenState extends State<AiTutorChatScreen> {
  final _msgCtrl = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'role': 'ai',
      'text': 'Xin chào Minh! Mình có thể giúp gì cho bài học Python hoặc Cấu trúc dữ liệu hôm nay?',
    },
  ];

  void _send([String? quickPrompt]) {
    final text = (quickPrompt ?? _msgCtrl.text).trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _messages.add({
        'role': 'ai',
        'text': _generateReply(text),
      });
    });
  }

  String _generateReply(String q) {
    if (q.toLowerCase().contains('while') || q.toLowerCase().contains('vòng lặp')) {
      return 'Vòng lặp `while` kiểm tra điều kiện trước mỗi lần chạy. Khi điều kiện là `False` hoặc gặp `break`, vòng lặp kết thúc.';
    }
    if (q.toLowerCase().contains('list') || q.toLowerCase().contains('tuple')) {
      return '`List` dùng ngoặc vuông `[]` (mutable - sửa được), còn `Tuple` dùng ngoặc tròn `()` (immutable - cố định).';
    }
    return 'Dựa trên ghi chú của bạn, khái niệm này giúp tối ưu hiệu năng và cấu trúc mã nguồn. Bạn có muốn xem phân tích chi tiết 3 bước không?';
  }

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      appBar: AppBar(
        title: const Text('AI Tutor Chat'),
        actions: [
          TextButton(
            onPressed: () => context.push('/ai-answer-detail'),
            child: const Text('Chi tiết giải đáp'),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _ChipBtn('Vòng lặp while hoạt động thế nào?',
                    () => _send('Vòng lặp while hoạt động thế nào?')),
                const SizedBox(width: 8),
                _ChipBtn('So sánh List và Tuple',
                    () => _send('So sánh List và Tuple')),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, idx) {
                final m = _messages[idx];
                final isUser = m['role'] == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isUser ? AppTheme.primaryPurple : AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: isUser
                          ? null
                          : Border.all(color: AppTheme.borderDark),
                    ),
                    child: Text(m['text']!,
                        style: const TextStyle(fontSize: 14, height: 1.4)),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              color: AppTheme.cardDark,
              border: Border(top: BorderSide(color: AppTheme.borderDark)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    decoration:
                        const InputDecoration(hintText: 'Nhập câu hỏi cho AI...'),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _send,
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    padding: const EdgeInsets.all(14),
                  ),
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _ChipBtn(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: AppTheme.cardDark,
      side: const BorderSide(color: AppTheme.borderDark),
      onPressed: onTap,
    );
  }
}

// Frame Figma: AI Answer Detail
class AiAnswerDetailScreen extends StatelessWidget {
  const AiAnswerDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      appBar: AppBar(title: const Text('AI Answer Detail')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const FigmaHeroBanner(
            badge: 'Phân tích chuyên sâu',
            title: 'Vòng lặp while hoạt động thế nào?',
            subtitle: 'Giải thích từng bước kèm ví dụ minh họa trực quan.',
          ),
          const SizedBox(height: 14),
          const FigmaSectionCard(
            badge: 'Bước 01 — Khái niệm',
            title: 'Kiểm tra điều kiện trước khi lặp',
            subtitle:
                'Python đánh giá biểu thức điều kiện; nếu True thì thực thi khối lệnh bên trong.',
          ),
          const SizedBox(height: 10),
          const FigmaSectionCard(
            badge: 'Bước 02 — Thực thi',
            badgeColor: AppTheme.accentTeal,
            title: 'Cập nhật biến điều khiển',
            subtitle:
                'Mỗi vòng lặp cần cập nhật biến đếm (vd: i += 1) để tiến tới điểm dừng.',
          ),
          const SizedBox(height: 10),
          const FigmaSectionCard(
            badge: 'Bước 03 — Ví dụ',
            badgeColor: AppTheme.accentAmber,
            title: 'while i < 5: print(i); i += 1',
            subtitle: 'In ra các số từ 0 đến 4 và tự động thoát khi i đạt 5.',
          ),
          const SizedBox(height: 20),
          FigmaPrimaryButton(
            label: 'Luyện tập với chủ đề này',
            onPressed: () => context.push('/ai-generator'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: AI Study Summary
class AiSummaryScreen extends StatelessWidget {
  const AiSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      appBar: AppBar(title: const Text('AI Study Summary')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const FigmaHeroBanner(
            badge: 'Tóm tắt tự động',
            title: 'Tóm tắt chương học Python',
            subtitle: 'Tổng hợp các ý cốt lõi giúp bạn ôn nhanh trước giờ kiểm tra.',
          ),
          const SizedBox(height: 12),
          const FigmaSectionCard(
            badge: 'Ý chính 01',
            badgeColor: AppTheme.accentTeal,
            title: 'Khái niệm cốt lõi',
            subtitle:
                'Vòng lặp for và while điều khiển luồng lặp; break thoát vòng lặp, continue bỏ qua chu kỳ hiện tại.',
          ),
          const SizedBox(height: 10),
          const FigmaSectionCard(
            badge: 'Ý chính 02',
            badgeColor: AppTheme.accentBlue,
            title: 'Điểm cần ghi nhớ',
            subtitle:
                'List có thể chỉnh sửa (mutable), Tuple bất biến (immutable) và tối ưu bộ nhớ.',
          ),
          const SizedBox(height: 20),
          FigmaPrimaryButton(
            label: 'Tạo bài trắc nghiệm từ tóm tắt',
            icon: Icons.auto_awesome,
            onPressed: () => context.push('/ai-generator'),
          ),
        ],
      ),
    );
  }
}
