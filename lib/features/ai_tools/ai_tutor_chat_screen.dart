import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';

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
        'text': _generateMockReply(text),
      });
    });
  }

  String _generateMockReply(String q) {
    if (q.toLowerCase().contains('vòng lặp') || q.toLowerCase().contains('while')) {
      return 'Vòng lặp `while` kiểm tra điều kiện trước mỗi lần lặp. Khi điều kiện trả về `False` hoặc gặp lệnh `break`, vòng lặp sẽ dừng lại.';
    }
    if (q.toLowerCase().contains('list') || q.toLowerCase().contains('tuple')) {
      return '`List` dùng ngoặc vuông `[]` và có thể chỉnh sửa (mutable). `Tuple` dùng ngoặc tròn `()` và bất biến (immutable), giúp tiết kiệm bộ nhớ hơn.';
    }
    return 'Dựa trên ghi chú của bạn, khái niệm này hoạt động theo cơ chế chia nhỏ bài toán và tối ưu hóa độ phức tạp thời gian. Bạn có muốn mình tạo 5 câu quiz kiểm tra phần này không?';
  }

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      appBar: AppBar(title: const Text('AI Tutor Chat')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _QuickChip(
                  label: 'Giải thích vòng lặp while',
                  onTap: () => _send('Giải thích vòng lặp while'),
                ),
                const SizedBox(width: 8),
                _QuickChip(
                  label: 'So sánh List và Tuple',
                  onTap: () => _send('So sánh List và Tuple'),
                ),
                const SizedBox(width: 8),
                _QuickChip(
                  label: 'Tóm tắt trọng tâm bài học',
                  onTap: () => _send('Tóm tắt trọng tâm bài học'),
                ),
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
                      color: isUser
                          ? AppTheme.primaryPurple
                          : AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: isUser
                          ? null
                          : Border.all(color: AppTheme.borderDark),
                    ),
                    child: Text(
                      m['text']!,
                      style: const TextStyle(fontSize: 14, height: 1.4),
                    ),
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
                    decoration: const InputDecoration(
                      hintText: 'Hỏi AI về nội dung ghi chú...',
                    ),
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

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickChip({required this.label, required this.onTap});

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
