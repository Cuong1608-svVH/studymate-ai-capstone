import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

// Frames Figma: Hồ sơ cá nhân, Chỉnh sửa hồ sơ, Cài đặt & Giao diện/Ngôn ngữ
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showEditProfileSheet(
      BuildContext context, WidgetRef ref, UserProfileState profile) {
    final nameCtrl = TextEditingController(text: profile.name);
    final goalCtrl = TextEditingController(text: profile.goal);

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
            const Text('Chỉnh sửa hồ sơ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Họ và tên'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: goalCtrl,
              decoration: const InputDecoration(labelText: 'Mục tiêu học tập'),
            ),
            const SizedBox(height: 16),
            FigmaPrimaryButton(
              label: 'Lưu thay đổi',
              onPressed: () {
                ref.read(userProfileProvider.notifier).updateProfile(
                      name: nameCtrl.text.trim(),
                      goal: goalCtrl.text.trim(),
                    );
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);

    return FigmaScaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Hồ sơ cá nhân',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          FigmaSectionCard(
            badge: 'Tài khoản sinh viên',
            title: profile.name,
            subtitle: '${profile.email} • Mục tiêu: ${profile.goal}',
            trailing: IconButton(
              icon: const Icon(Icons.edit_outlined,
                  color: AppTheme.primaryPurple),
              onPressed: () => _showEditProfileSheet(context, ref, profile),
            ),
          ),
          const SizedBox(height: 12),
          const FigmaSectionCard(
            badge: 'Đồng bộ hóa Offline-First',
            badgeColor: AppTheme.accentTeal,
            title: 'SQLite / Drift & Firebase Firestore',
            subtitle: 'Tất cả ghi chú & kết quả quiz đã đồng bộ an toàn.',
          ),
          const SizedBox(height: 20),
          const Text('Giao diện & Ngôn ngữ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderDark),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ngôn ngữ ứng dụng',
                    style:
                        TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                const SizedBox(height: 10),
                Row(
                  children: ['Tiếng Việt', 'English'].map((lang) {
                    final active = profile.language == lang;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Center(child: Text(lang)),
                          selected: active,
                          selectedColor: AppTheme.primaryPurple,
                          backgroundColor: AppTheme.bgDark,
                          onSelected: (_) => ref
                              .read(userProfileProvider.notifier)
                              .setLanguage(lang),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 24, color: AppTheme.borderDark),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Nhắc nhở học tập hằng ngày',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: const Text('Thông báo lúc 20:00 mỗi tối',
                      style: TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                  value: profile.dailyReminder,
                  activeColor: AppTheme.accentTeal,
                  onChanged: (v) => ref
                      .read(userProfileProvider.notifier)
                      .toggleReminder(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: 'Đăng xuất',
            color: AppTheme.cardDark,
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
