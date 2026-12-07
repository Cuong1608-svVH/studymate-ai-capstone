import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';

class StudyTasksScreen extends StatefulWidget {
  const StudyTasksScreen({super.key});

  @override
  State<StudyTasksScreen> createState() => _StudyTasksScreenState();
}

class _StudyTasksScreenState extends State<StudyTasksScreen> {
  final List<Map<String, dynamic>> _tasks = [
    {
      'title': 'Hoàn thành 10 câu Quiz Python',
      'sub': 'Ưu tiên cao • 15 phút',
      'done': true,
    },
    {
      'title': 'Ôn tập 15 thẻ Flashcard Cấu trúc dữ liệu',
      'sub': 'Ghi nhớ chủ động • 10 phút',
      'done': false,
    },
    {
      'title': 'Tóm tắt ghi chú chương 3 Toán cao cấp',
      'sub': 'Dùng AI Study Summary • 20 phút',
      'done': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final completed = _tasks.where((t) => t['done'] == true).length;

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: const Text('Nhiệm vụ hôm nay')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.accentTeal,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$completed / ${_tasks.length} nhiệm vụ đã hoàn thành',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Duy trì thói quen học đều đặn mỗi ngày để giữ chuỗi streak!',
                  style: TextStyle(color: Colors.black87, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(_tasks.length, (i) {
            final item = _tasks[i];
            final done = item['done'] as bool;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FigmaSectionCard(
                badge: done ? 'Đã xong' : 'Cần làm',
                badgeColor: done ? AppTheme.accentTeal : AppTheme.accentAmber,
                title: item['title'] as String,
                subtitle: item['sub'] as String,
                trailing: Checkbox(
                  value: done,
                  activeColor: AppTheme.accentTeal,
                  onChanged: (v) => setState(() => _tasks[i]['done'] = v ?? false),
                ),
                onTap: () => setState(() => _tasks[i]['done'] = !done),
              ),
            );
          }),
        ],
      ),
    );
  }
}
