import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscure = true;
  final _emailCtrl = TextEditingController(text: 'student@studymate.ai');
  final _passCtrl = TextEditingController(text: '12345678');

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text(
              _isLogin ? 'Chào mừng trở lại' : 'Tạo tài khoản mới',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              _isLogin
                  ? 'Đăng nhập để tiếp tục hành trình học tập cùng AI'
                  : 'Đăng ký để đồng bộ ghi chú và bộ câu hỏi lên đám mây',
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            const Text('Email',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            TextField(controller: _emailCtrl),
            const SizedBox(height: 16),
            const Text('Mật khẩu',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            TextField(
              controller: _passCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                suffixIcon: IconButton(
                  icon: Icon(_obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/forgot-password'),
                child: const Text('Quên mật khẩu?'),
              ),
            ),
            const FigmaSectionCard(
              badge: 'Offline-First Sync',
              badgeColor: AppTheme.accentTeal,
              title: 'Tài khoản cục bộ sẵn sàng',
              subtitle:
                  'Mọi ghi chú lưu vào SQLite/Drift trước và tự động đồng bộ Firebase.',
            ),
            const SizedBox(height: 24),
            FigmaPrimaryButton(
              label: _isLogin ? 'Đăng nhập' : 'Đăng ký & Xác thực Email',
              onPressed: () {
                if (_isLogin) {
                  context.go('/home');
                } else {
                  context.push('/verify-email');
                }
              },
            ),
            const SizedBox(height: 12),
            FigmaPrimaryButton(
              label: _isLogin
                  ? 'Chưa có tài khoản? Đăng ký ngay'
                  : 'Đã có tài khoản? Đăng nhập',
              color: AppTheme.cardDark,
              onPressed: () => setState(() => _isLogin = !_isLogin),
            ),
          ],
        ),
      ),
    );
  }
}

// Frame Figma: Quên mật khẩu
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController(text: 'student@studymate.ai');

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      appBar: AppBar(title: const Text('Quên mật khẩu')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const FigmaHeroBanner(
              badge: 'Khôi phục tài khoản',
              title: 'Đặt lại mật khẩu an toàn',
              subtitle:
                  'Nhập email sinh viên của bạn để nhận liên kết khôi phục mật khẩu.',
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(
                labelText: 'Email đã đăng ký',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const Spacer(),
            FigmaPrimaryButton(
              label: 'Gửi liên kết khôi phục',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Đã gửi email đặt lại mật khẩu!')),
                );
                context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Frame Figma: Xác thực Email (màu vàng Amber)
class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      orbColor: AppTheme.accentAmber,
      appBar: AppBar(title: const Text('Xác thực email')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const FigmaHeroBanner(
              badge: 'Bảo mật tài khoản',
              title: 'Kiểm tra hộp thư của bạn',
              subtitle:
                  'Chúng tôi đã gửi mã xác nhận 6 số tới student@studymate.ai.',
              color: AppTheme.accentAmber,
              textColor: Colors.black,
            ),
            const SizedBox(height: 18),
            const FigmaSectionCard(
              badge: 'Trạng thái',
              badgeColor: AppTheme.accentAmber,
              title: 'Chờ xác nhận liên kết',
              subtitle: 'Sau khi xác thực, dữ liệu của bạn sẽ được sao lưu đám mây.',
            ),
            const Spacer(),
            FigmaPrimaryButton(
              label: 'Xác nhận & Vào trang chủ',
              color: AppTheme.accentAmber,
              textColor: Colors.black,
              onPressed: () => context.go('/home'),
            ),
          ],
        ),
      ),
    );
  }
}
