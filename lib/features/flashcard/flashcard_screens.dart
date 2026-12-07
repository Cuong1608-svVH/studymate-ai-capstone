import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

// Frame Figma: Chi tiết bộ thẻ ghi nhớ
class FlashcardDeckScreen extends ConsumerWidget {
  const FlashcardDeckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(flashcardsProvider);

    return FigmaScaffold(
      appBar: AppBar(title: const Text('Chi tiết bộ thẻ ghi nhớ')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: 'Spaced Repetition',
            title: '${cards.length} thẻ • Chủ đề tổng hợp',
            subtitle: 'Ôn tập chủ động và đánh giá mức độ ghi nhớ từng thẻ.',
          ),
          const SizedBox(height: 16),
          ...cards.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSectionCard(
                  badge: '${c.deckName} • ${c.memoryRating}',
                  badgeColor: AppTheme.accentTeal,
                  title: c.front,
                  subtitle: c.back,
                ),
              )),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: 'Bắt đầu học thẻ',
            color: AppTheme.accentTeal,
            textColor: Colors.black,
            onPressed: () => context.push('/flashcard-study'),
          ),
          const SizedBox(height: 10),
          FigmaPrimaryButton(
            label: 'Tạo thẻ ghi nhớ mới',
            color: AppTheme.cardDark,
            icon: Icons.add,
            onPressed: () => context.push('/flashcard-create'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Thẻ ghi nhớ đang học + Đánh giá mức độ ghi nhớ (Quên / Khó / Tốt / Dễ)
class FlashcardStudyScreen extends ConsumerStatefulWidget {
  const FlashcardStudyScreen({super.key});

  @override
  ConsumerState<FlashcardStudyScreen> createState() =>
      _FlashcardStudyScreenState();
}

class _FlashcardStudyScreenState extends ConsumerState<FlashcardStudyScreen> {
  int _idx = 0;
  bool _flipped = false;

  void _rateAndNext(String cardId, String rating) {
    ref.read(flashcardsProvider.notifier).rateCard(cardId, rating);
    final total = ref.read(flashcardsProvider).length;
    if (_idx < total - 1) {
      setState(() {
        _idx++;
        _flipped = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã hoàn thành lượt ôn tập bộ thẻ!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(flashcardsProvider);
    final card = cards[_idx];

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: Text('Thẻ đang học (${_idx + 1}/${cards.length})')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _flipped = !_flipped),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _flipped ? pi : 0),
                duration: const Duration(milliseconds: 380),
                builder: (context, angle, _) {
                  final showBack = angle > pi / 2;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: Container(
                      height: 290,
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.flashcardCream,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..rotateY(showBack ? pi : 0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              showBack ? 'ĐÁP ÁN & VÍ DỤ' : 'CÂU HỎI / THUẬT NGỮ',
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              showBack ? card.back : card.front,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFF0F172A),
                                fontSize: showBack ? 17 : 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (showBack) ...[
                              const SizedBox(height: 12),
                              Text(
                                card.example,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 12.5,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Spacer(),
            if (!_flipped)
              FigmaPrimaryButton(
                label: 'Lật thẻ & xem đáp án',
                color: AppTheme.accentTeal,
                textColor: Colors.black,
                onPressed: () => setState(() => _flipped = true),
              )
            else ...[
              const Text(
                'Đánh giá mức độ ghi nhớ của bạn:',
                style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _RatingBtn(
                    label: 'Quên',
                    color: AppTheme.accentRose,
                    onTap: () => _rateAndNext(card.id, 'Quên'),
                  ),
                  const SizedBox(width: 8),
                  _RatingBtn(
                    label: 'Khó',
                    color: AppTheme.accentAmber,
                    onTap: () => _rateAndNext(card.id, 'Khó'),
                  ),
                  const SizedBox(width: 8),
                  _RatingBtn(
                    label: 'Tốt',
                    color: AppTheme.accentBlue,
                    onTap: () => _rateAndNext(card.id, 'Tốt'),
                  ),
                  const SizedBox(width: 8),
                  _RatingBtn(
                    label: 'Dễ',
                    color: AppTheme.accentTeal,
                    onTap: () => _rateAndNext(card.id, 'Dễ'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RatingBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _RatingBtn(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: color.withOpacity(0.18),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color),
          ),
          child: Center(
            child: Text(label,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
        ),
      ),
    );
  }
}

// Frame Figma: Tạo thẻ ghi nhớ mới
class FlashcardCreateScreen extends ConsumerStatefulWidget {
  const FlashcardCreateScreen({super.key});

  @override
  ConsumerState<FlashcardCreateScreen> createState() =>
      _FlashcardCreateScreenState();
}

class _FlashcardCreateScreenState extends ConsumerState<FlashcardCreateScreen> {
  final _frontCtrl = TextEditingController();
  final _backCtrl = TextEditingController();
  final _exampleCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: const Text('Tạo thẻ ghi nhớ mới')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const FigmaHeroBanner(
            badge: 'Bộ thẻ cá nhân',
            title: 'Thêm câu hỏi, đáp án và ví dụ',
            subtitle: 'Tự tạo flashcard giúp ghi nhớ sâu hơn trong lúc ôn bài.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _frontCtrl,
            decoration:
                const InputDecoration(labelText: 'Mặt trước (Câu hỏi / Thuật ngữ)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _backCtrl,
            maxLines: 3,
            decoration:
                const InputDecoration(labelText: 'Mặt sau (Định nghĩa / Đáp án)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _exampleCtrl,
            decoration: const InputDecoration(labelText: 'Ví dụ minh họa'),
          ),
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: 'Lưu thẻ ghi nhớ',
            color: AppTheme.accentTeal,
            textColor: Colors.black,
            onPressed: () {
              if (_frontCtrl.text.trim().isNotEmpty &&
                  _backCtrl.text.trim().isNotEmpty) {
                ref.read(flashcardsProvider.notifier).addFlashcard(
                      'Thẻ tự tạo',
                      _frontCtrl.text.trim(),
                      _backCtrl.text.trim(),
                      _exampleCtrl.text.trim(),
                    );
                context.pop();
              }
            },
          ),
        ],
      ),
    );
  }
}

// Frames Figma: Từ vựng học thuật & Luyện từ vựng
class AcademicVocabScreen extends StatefulWidget {
  const AcademicVocabScreen({super.key});

  @override
  State<AcademicVocabScreen> createState() => _AcademicVocabScreenState();
}

class _AcademicVocabScreenState extends State<AcademicVocabScreen> {
  int _practiceIndex = 0;
  int? _selectedOption;

  @override
  Widget build(BuildContext context) {
    final vocabList = AiStudyService.getAcademicVocab();
    final current = vocabList[_practiceIndex];

    return FigmaScaffold(
      appBar: AppBar(title: const Text('Từ vựng học thuật & Luyện tập')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const FigmaHeroBanner(
            badge: 'Academic English',
            title: 'Bộ từ vựng tiếng Anh chuyên ngành',
            subtitle: 'Chọn nghĩa tiếng Việt phù hợp nhất cho từ vựng dưới đây.',
          ),
          const SizedBox(height: 16),
          FigmaSectionCard(
            badge: 'Luyện từ vựng (${_practiceIndex + 1}/${vocabList.length})',
            badgeColor: AppTheme.accentTeal,
            title: '${current.word}  ${current.phonetic}',
            subtitle: 'Ví dụ: "${current.example}"',
          ),
          const SizedBox(height: 14),
          ...List.generate(current.options.length, (i) {
            final isPicked = _selectedOption == i;
            final isRight = i == current.correctIndex;
            Color border = AppTheme.borderDark;
            if (_selectedOption != null) {
              if (isRight) border = AppTheme.accentTeal;
              if (isPicked && !isRight) border = AppTheme.accentRose;
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FigmaSectionCard(
                badge: String.fromCharCode(65 + i),
                badgeColor: border == AppTheme.borderDark
                    ? AppTheme.primaryPurple
                    : border,
                title: current.options[i],
                subtitle: _selectedOption != null && isRight
                    ? 'Đáp án chính xác!'
                    : 'Chạm để chọn đáp án',
                borderColor: border,
                onTap: () => setState(() => _selectedOption = i),
              ),
            );
          }),
          const SizedBox(height: 14),
          FigmaPrimaryButton(
            label: 'Từ tiếp theo',
            onPressed: () {
              setState(() {
                _selectedOption = null;
                _practiceIndex = (_practiceIndex + 1) % vocabList.length;
              });
            },
          ),
        ],
      ),
    );
  }
}
