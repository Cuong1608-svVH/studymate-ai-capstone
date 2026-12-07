import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';

class AiSummaryScreen extends StatelessWidget {
  const AiSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      appBar: AppBar(title: const Text('AI Study Summary')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const FigmaSectionCard(
            badge: 'Tóm tắt tự động',
            title: 'Tóm tắt chương học Python',
            subtitle:
                'Tổng hợp các ý chính từ 12 ghi chú giúp bạn ôn nhanh trong 3 phút trước giờ kiểm tra.',
          ),
          const SizedBox(height: 12),
          const FigmaSectionCard(
            badge: 'Ý chính 01',
            badgeColor: AppTheme.accentTeal,
            title: 'Khái niệm cốt lõi',
            subtitle:
                'Vòng lặp for và while điều khiển luồng lặp; break thoát vòng lặp, continue chuyển sang chu kỳ tiếp theo.',
          ),
          const SizedBox(height: 12),
          const FigmaSectionCard(
            badge: 'Ý chính 02',
            badgeColor: AppTheme.accentBlue,
            title: 'Điểm cần ghi nhớ',
            subtitle:
                'List có thể thay đổi phần tử (mutable), trong khi Tuple là bất biến (immutable) và tối ưu bộ nhớ.',
          ),
          const SizedBox(height: 12),
          const FigmaSectionCard(
            badge: 'Ý chính 03',
            badgeColor: AppTheme.accentAmber,
            title: 'Ghi chú ôn tập',
            subtitle:
                'Luôn kiểm tra điều kiện dừng của vòng lặp while để tránh lỗi lặp vô hạn (Infinite Loop).',
          ),
          const SizedBox(height: 24),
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
