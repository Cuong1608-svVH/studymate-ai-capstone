import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/study_providers.dart';
import '../../features/ai_generator/ai_generator_screen.dart';
import '../../features/ai_tools/ai_tools_screens.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/flashcard/flashcard_screens.dart';
import '../../features/focus/focus_screens.dart';
import '../../features/history/history_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/search_and_notifications.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/quiz/quiz_screens.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/subjects/notes_screens.dart';
import '../../features/subjects/subjects_screen.dart';
import '../theme/app_theme.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  errorBuilder: (context, state) => Scaffold(
    backgroundColor: AppTheme.bgDark,
    body: Center(
      child: ElevatedButton(
        onPressed: () => context.go('/home'),
        child: const Text('Quay về Trang chủ'),
      ),
    ),
  ),
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    GoRoute(
        path: '/onboarding-goals',
        builder: (_, __) => const OnboardingGoalsScreen()),
    GoRoute(
        path: '/onboarding-interests',
        builder: (_, __) => const OnboardingInterestsScreen()),
    GoRoute(path: '/login', builder: (_, __) => const AuthScreen()),
    GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen()),
    GoRoute(
        path: '/verify-email', builder: (_, __) => const VerifyEmailScreen()),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/subjects', builder: (_, __) => const SubjectsScreen()),
        GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
        GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      ],
    ),
    GoRoute(
        path: '/global-search',
        builder: (_, __) => const GlobalSearchScreen()),
    GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsScreen()),
    GoRoute(
      path: '/subject-detail/:id',
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        return Consumer(
          builder: (context, ref, _) {
            final subjects = ref.watch(subjectsProvider);
            final subject = subjects.where((s) => s.id == id).firstOrNull;
            if (subject == null) {
              return const _NotFoundFallback(message: 'Không tìm thấy môn học');
            }
            return SubjectDetailScreen(subject: subject);
          },
        );
      },
    ),
    GoRoute(
        path: '/notes-library',
        builder: (_, __) => const NotesLibraryScreen()),
    GoRoute(
      path: '/note-detail/:id',
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        return Consumer(
          builder: (context, ref, _) {
            final notes = ref.watch(notesProvider);
            final note = notes.where((n) => n.id == id).firstOrNull;
            if (note == null) {
              return const _NotFoundFallback(message: 'Không tìm thấy ghi chú');
            }
            return NoteDetailScreen(note: note);
          },
        );
      },
    ),
    GoRoute(
      path: '/note-editor',
      builder: (_, state) {
        final subjectId = state.uri.queryParameters['subjectId'];
        final noteId = state.uri.queryParameters['noteId'];
        return Consumer(
          builder: (context, ref, _) {
            final subject = subjectId == null
                ? null
                : ref
                    .watch(subjectsProvider)
                    .where((s) => s.id == subjectId)
                    .firstOrNull;
            final existingNote = noteId == null
                ? null
                : ref
                    .watch(notesProvider)
                    .where((n) => n.id == noteId)
                    .firstOrNull;
            return NoteEditorScreen(
              subject: subject,
              existingNote: existingNote,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/ai-generator',
      builder: (_, state) {
        final noteId = state.uri.queryParameters['noteId'];
        return Consumer(
          builder: (context, ref, _) {
            final initialNote = noteId == null
                ? null
                : ref
                    .watch(notesProvider)
                    .where((n) => n.id == noteId)
                    .firstOrNull;
            return AiGeneratorScreen(initialNote: initialNote);
          },
        );
      },
    ),
    GoRoute(
      path: '/quiz-intro',
      builder: (_, __) => Consumer(
        builder: (context, ref, _) {
          final session = ref.watch(activeQuizSessionProvider);
          if (session == null) {
            return const _NotFoundFallback(
                message: 'Chưa có phiên bài kiểm tra nào được khởi tạo');
          }
          return QuizIntroScreen(session: session);
        },
      ),
    ),
    GoRoute(
      path: '/quiz',
      builder: (_, __) => Consumer(
        builder: (context, ref, _) {
          final session = ref.watch(activeQuizSessionProvider);
          if (session == null) {
            return const _NotFoundFallback(
                message: 'Phiên làm bài đã hết hạn');
          }
          return QuizScreen(
            title: session.title,
            subjectName: session.subjectName,
            questions: session.questions,
          );
        },
      ),
    ),
    GoRoute(
      path: '/quiz-result/:id',
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        return Consumer(
          builder: (context, ref, _) {
            final result = ref
                .watch(quizHistoryProvider)
                .where((r) => r.id == id)
                .firstOrNull;
            if (result == null) {
              return const _NotFoundFallback(
                  message: 'Không tìm thấy kết quả bài làm');
            }
            return QuizResultScreen(result: result);
          },
        );
      },
    ),
    GoRoute(
        path: '/flashcards', builder: (_, __) => const FlashcardDeckScreen()),
    GoRoute(
        path: '/flashcard-study',
        builder: (_, __) => const FlashcardStudyScreen()),
    GoRoute(
        path: '/flashcard-create',
        builder: (_, __) => const FlashcardCreateScreen()),
    GoRoute(path: '/vocab', builder: (_, __) => const AcademicVocabScreen()),
    GoRoute(path: '/ai-chat', builder: (_, __) => const AiTutorChatScreen()),
    GoRoute(
        path: '/ai-answer-detail',
        builder: (_, __) => const AiAnswerDetailScreen()),
    GoRoute(path: '/ai-summary', builder: (_, __) => const AiSummaryScreen()),
    GoRoute(path: '/pomodoro', builder: (_, __) => const PomodoroScreen()),
    GoRoute(
        path: '/tasks',
        builder: (_, __) => const StudyTasksAndScheduleScreen()),
  ],
);

class _NotFoundFallback extends StatelessWidget {
  final String message;
  const _NotFoundFallback({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(title: const Text('Thông báo')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Về Trang chủ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _index(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    if (loc.startsWith('/subjects')) return 1;
    if (loc.startsWith('/history')) return 2;
    if (loc.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.cardDark,
        indicatorColor: AppTheme.primaryPurple.withOpacity(0.22),
        selectedIndex: _index(context),
        onDestinationSelected: (i) {
          if (i == 0) context.go('/home');
          if (i == 1) context.go('/subjects');
          if (i == 2) context.go('/history');
          if (i == 3) context.go('/profile');
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Trang chủ'),
          NavigationDestination(
              icon: Icon(Icons.folder_outlined),
              selectedIcon: Icon(Icons.folder_rounded),
              label: 'Môn học'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Lịch sử'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Cá nhân'),
        ],
      ),
    );
  }
}
