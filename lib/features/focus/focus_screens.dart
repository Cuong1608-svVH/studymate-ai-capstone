import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';

// Frames Figma: Nhiệm vụ hôm nay & Lịch học tuần
class StudyTasksAndScheduleScreen extends StatefulWidget {
  const StudyTasksAndScheduleScreen({super.key});

  @override
  State<StudyTasksAndScheduleScreen> createState() =>
      _StudyTasksAndScheduleScreenState();
}

class _StudyTasksAndScheduleScreenState
    extends State<StudyTasksAndScheduleScreen> {
  final List<Map<String, dynamic>> _tasks = [
    {
      'title': 'Hoàn thành 10 câu Quiz Lập trình Python',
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
      appBar: AppBar(title: const Text('Nhiệm vụ & Lịch học tuần')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: 'Nhiệm vụ hôm nay',
            title: '$completed / ${_tasks.length} nhiệm vụ đã hoàn thành',
            subtitle: 'Duy trì thói quen học đều đặn để giữ chuỗi 12 ngày streak!',
            color: AppTheme.accentTeal,
            textColor: Colors.black,
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 14),
          const Text('Lịch học tuần này',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const FigmaSectionCard(
            badge: 'Thứ 2 – Thứ 4',
            badgeColor: AppTheme.primaryPurple,
            title: 'Lập trình Python & Cấu trúc dữ liệu',
            subtitle: '20:00 – 21:30 • Luyện Quiz AI & Flashcard',
          ),
          const SizedBox(height: 10),
          const FigmaSectionCard(
            badge: 'Thứ 5 – Chủ nhật',
            badgeColor: AppTheme.accentBlue,
            title: 'Toán cao cấp & Tiếng Anh học thuật',
            subtitle: '19:30 – 21:00 • Tóm tắt tài liệu & Từ vựng',
          ),
          const SizedBox(height: 18),
          FigmaPrimaryButton(
            label: 'Mở đồng hồ tập trung Pomodoro',
            color: AppTheme.accentBlue,
            icon: Icons.timer_outlined,
            onPressed: () => context.push('/pomodoro'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Đồng hồ tập trung + Tổng kết phiên học
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const int _initialSeconds = 25 * 60;
  int _remaining = _initialSeconds;
  bool _running = false;
  Timer? _timer;

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_remaining > 0) {
          setState(() => _remaining--);
        } else {
          t.cancel();
          setState(() => _running = false);
          _showSessionSummary();
        }
      });
    }
  }

  void _showSessionSummary() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FigmaHeroBanner(
              badge: 'Tổng kết phiên học',
              title: 'Hoàn thành phiên tập trung! 🎉',
              subtitle: 'Bạn đã giữ tập trung sâu 25 phút (+50 điểm kinh nghiệm).',
            ),
            const SizedBox(height: 18),
            FigmaPrimaryButton(
              label: 'Tiếp tục làm Quiz kiểm tra',
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/ai-generator');
              },
            ),
          ],
        ),
      ),
    );
  }

  String get _timeText {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      appBar: AppBar(title: const Text('Đồng hồ tập trung')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const FigmaHeroBanner(
              badge: 'Pomodoro Mode',
              title: 'Tập trung sâu 25 phút',
              subtitle: 'Tạm gác xao nhãng để hoàn thành mục tiêu học tập.',
              color: AppTheme.accentBlue,
            ),
            const Spacer(),
            Container(
              width: 225,
              height: 225,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.cardDark,
                border: Border.all(color: AppTheme.accentBlue, width: 4),
              ),
              child: Center(
                child: Text(
                  _timeText,
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: FigmaPrimaryButton(
                    label: 'Hoàn thành sớm',
                    color: AppTheme.cardDark,
                    onPressed: _showSessionSummary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FigmaPrimaryButton(
                    label: _running ? 'Tạm dừng' : 'Bắt đầu phiên',
                    color: AppTheme.accentBlue,
                    onPressed: _toggle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
