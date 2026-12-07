import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StudyMateLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const StudyMateLogo({super.key, this.size = 72, this.showText = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryPurple, AppTheme.accentTeal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryPurple.withOpacity(0.45),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.auto_stories_rounded,
                  color: Colors.white, size: size * 0.5),
              Positioned(
                top: size * 0.16,
                right: size * 0.16,
                child: Icon(Icons.auto_awesome,
                    color: const Color(0xFFFDE047), size: size * 0.24),
              ),
            ],
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 14),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: size * 0.34,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
              children: const [
                TextSpan(text: 'StudyMate '),
                TextSpan(
                  text: 'AI',
                  style: TextStyle(color: AppTheme.primaryPurple),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
