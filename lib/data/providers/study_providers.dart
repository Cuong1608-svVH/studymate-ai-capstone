import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/study_models.dart';

// 1. State quản lý Môn học (CRUD đầy đủ)
class SubjectsNotifier extends StateNotifier<List<SubjectModel>> {
  SubjectsNotifier()
      : super([
          SubjectModel(
            id: 'py',
            name: 'Lập trình Python',
            description: 'Cú pháp cơ bản, vòng lặp, cấu trúc dữ liệu & OOP',
            progressText: '12 ghi chú • 85% hoàn thành',
            mastery: 0.85,
          ),
          SubjectModel(
            id: 'math',
            name: 'Toán cao cấp',
            description: 'Giải tích, đại số tuyến tính & xác suất thống kê',
            progressText: '8 ghi chú • 72% hoàn thành',
            mastery: 0.72,
          ),
          SubjectModel(
            id: 'dsa',
            name: 'Cấu trúc dữ liệu',
            description: 'Cây nhị phân, đồ thị, thuật toán sắp xếp & tìm kiếm',
            progressText: '15 ghi chú • 90% hoàn thành',
            mastery: 0.90,
          ),
          SubjectModel(
            id: 'eng',
            name: 'Tiếng Anh',
            description: 'Từ vựng học thuật, ngữ pháp & đọc hiểu IELTS',
            progressText: '10 ghi chú • 68% hoàn thành',
            mastery: 0.68,
          ),
        ]);

  void addSubject(String name, String description) {
    state = [
      ...state,
      SubjectModel(
        id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        description: description,
        progressText: '0 ghi chú • Mới tạo',
        mastery: 0.1,
      ),
    ];
  }

  void deleteSubject(String id) {
    state = state.where((s) => s.id != id).toList();
  }
}

final subjectsProvider =
    StateNotifierProvider<SubjectsNotifier, List<SubjectModel>>(
        (ref) => SubjectsNotifier());

// 2. State quản lý Ghi chú (Thêm, Sửa, Xóa reactive)
class NotesNotifier extends StateNotifier<List<NoteModel>> {
  NotesNotifier()
      : super([
          NoteModel(
            id: 'n1',
            subjectId: 'py',
            subjectName: 'Lập trình Python',
            title: 'Vòng lặp và câu điều kiện',
            content:
                'Vòng lặp for dùng để duyệt qua các phần tử của chuỗi, danh sách (list), tuple hoặc range(). '
                'Vòng lặp while tiếp tục thực thi khối lệnh chừng nào điều kiện kiểm tra còn đúng (True). '
                'Lệnh break thoát ngay khỏi vòng lặp, trong khi continue bỏ qua lần lặp hiện tại.',
            keyTakeaway: 'Dùng for khi biết trước số lần lặp; dùng while khi lặp theo điều kiện.',
            updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
            isSynced: true,
          ),
          NoteModel(
            id: 'n2',
            subjectId: 'py',
            subjectName: 'Lập trình Python',
            title: 'List và Tuple trong Python',
            content:
                'List là cấu trúc dữ liệu linh hoạt (mutable), cho phép thêm, sửa, xóa phần tử bằng ngoặc vuông []. '
                'Tuple là bất biến (immutable), dùng ngoặc tròn () và tối ưu bộ nhớ hơn.',
            keyTakeaway: 'List = mutable []; Tuple = immutable ().',
            updatedAt: DateTime.now().subtract(const Duration(days: 1)),
            isSynced: false,
          ),
          NoteModel(
            id: 'n3',
            subjectId: 'dsa',
            subjectName: 'Cấu trúc dữ liệu',
            title: 'Độ phức tạp thuật toán Big-O',
            content:
                'Big-O đánh giá tốc độ tăng trưởng thời gian chạy theo kích thước đầu vào n. '
                'Tìm kiếm nhị phân có độ phức tạp O(log n), sắp xếp nhanh trung bình O(n log n).',
            keyTakeaway: 'O(1) < O(log n) < O(n) < O(n log n) < O(n²).',
            updatedAt: DateTime.now().subtract(const Duration(days: 2)),
            isSynced: true,
          ),
        ]);

  void addNote({
    required String subjectId,
    required String subjectName,
    required String title,
    required String content,
    String keyTakeaway = 'Ghi chú học tập mới tạo',
  }) {
    state = [
      NoteModel(
        id: 'note_${DateTime.now().millisecondsSinceEpoch}',
        subjectId: subjectId,
        subjectName: subjectName,
        title: title,
        content: content,
        keyTakeaway: keyTakeaway,
        updatedAt: DateTime.now(),
        isSynced: false,
      ),
      ...state,
    ];
  }

  void updateNote(NoteModel updated) {
    state = [
      for (final item in state)
        if (item.id == updated.id)
          updated.copyWith(updatedAt: DateTime.now(), isSynced: false)
        else
          item,
    ];
  }

  void deleteNote(String id) {
    state = state.where((n) => n.id != id).toList();
  }
}

final notesProvider =
    StateNotifierProvider<NotesNotifier, List<NoteModel>>((ref) => NotesNotifier());

// 3. State quản lý Lịch sử Quiz
class QuizHistoryNotifier extends StateNotifier<List<QuizResultModel>> {
  QuizHistoryNotifier() : super([]);

  void addResult(QuizResultModel result) {
    state = [result, ...state];
  }
}

final quizHistoryProvider =
    StateNotifierProvider<QuizHistoryNotifier, List<QuizResultModel>>(
        (ref) => QuizHistoryNotifier());

// 4. State quản lý Flashcard + Spaced Repetition
class FlashcardsNotifier extends StateNotifier<List<FlashcardModel>> {
  FlashcardsNotifier()
      : super([
          FlashcardModel(
            id: 'fc1',
            deckName: 'Lập trình Python',
            front: 'List và Tuple khác nhau thế nào?',
            back: 'List linh hoạt (mutable), có thể thêm/sửa/xóa. Tuple bất biến (immutable).',
            example: 'my_list = [1, 2] | my_tuple = (1, 2)',
          ),
          FlashcardModel(
            id: 'fc2',
            deckName: 'Kiến trúc Offline-First',
            front: 'Sync Queue hoạt động ra sao?',
            back: 'Lưu mọi thay đổi vào SQLite/Drift trước, sau đó đẩy lên Firebase Firestore khi có Internet.',
            example: 'isSynced = false -> Online -> Sync Firestore',
          ),
          FlashcardModel(
            id: 'fc3',
            deckName: 'Cấu trúc dữ liệu',
            front: 'Độ phức tạp của Binary Search?',
            back: 'O(log n) trên mảng đã được sắp xếp tăng dần hoặc giảm dần.',
            example: '1,000 phần tử chỉ cần tối đa 10 bước tìm kiếm.',
          ),
        ]);

  void addFlashcard(String deckName, String front, String back, String example) {
    state = [
      ...state,
      FlashcardModel(
        id: 'fc_${DateTime.now().millisecondsSinceEpoch}',
        deckName: deckName,
        front: front,
        back: back,
        example: example,
      ),
    ];
  }

  void rateCard(String id, String rating) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(memoryRating: rating) else c,
    ];
  }
}

final flashcardsProvider =
    StateNotifierProvider<FlashcardsNotifier, List<FlashcardModel>>(
        (ref) => FlashcardsNotifier());

// 5. State Thông báo
class NotificationsNotifier extends StateNotifier<List<AppNotificationItem>> {
  NotificationsNotifier()
      : super([
          AppNotificationItem(
            id: 'noti1',
            badge: 'Chuỗi học tập',
            title: 'Bạn đang đi đúng hướng!',
            subtitle: 'Duy trì 12 ngày streak liên tiếp. Hoàn thành 1 quiz nữa để đạt huy hiệu mới.',
          ),
          AppNotificationItem(
            id: 'noti2',
            badge: 'AI Generator',
            title: 'Bộ câu hỏi Python đã sẵn sàng',
            subtitle: '5 câu hỏi từ ghi chú "Vòng lặp và câu điều kiện" đã lưu cục bộ.',
          ),
          AppNotificationItem(
            id: 'noti3',
            badge: 'Nhắc ôn tập',
            title: '3 thẻ Flashcard đến hạn ôn lại',
            subtitle: 'Ôn tập ngắt quãng giúp tăng 80% khả năng ghi nhớ dài hạn.',
          ),
        ]);

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotificationItem>>(
        (ref) => NotificationsNotifier());

// 6. User Profile State
class UserProfileState {
  final String name;
  final String email;
  final String goal;
  final List<String> interests;
  final String language;
  final bool dailyReminder;

  UserProfileState({
    this.name = 'Nguyễn Văn Minh',
    this.email = 'student@studymate.ai',
    this.goal = 'Ôn thi & Nâng cao GPA',
    this.interests = const ['Lập trình & AI', 'Toán & Logic'],
    this.language = 'Tiếng Việt',
    this.dailyReminder = true,
  });

  UserProfileState copyWith({
    String? name,
    String? email,
    String? goal,
    List<String>? interests,
    String? language,
    bool? dailyReminder,
  }) {
    return UserProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      goal: goal ?? this.goal,
      interests: interests ?? this.interests,
      language: language ?? this.language,
      dailyReminder: dailyReminder ?? this.dailyReminder,
    );
  }
}

class UserProfileNotifier extends StateNotifier<UserProfileState> {
  UserProfileNotifier() : super(UserProfileState());

  void updateProfile({String? name, String? email, String? goal, List<String>? interests}) {
    state = state.copyWith(name: name, email: email, goal: goal, interests: interests);
  }

  void setLanguage(String lang) => state = state.copyWith(language: lang);
  void toggleReminder(bool v) => state = state.copyWith(dailyReminder: v);
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfileState>(
        (ref) => UserProfileNotifier());

// 7. Phiên Quiz hiện tại (thay thế state.extra)
class ActiveQuizSession {
  final String title;
  final String subjectName;
  final String difficulty;
  final List<QuestionModel> questions;

  ActiveQuizSession({
    required this.title,
    required this.subjectName,
    required this.difficulty,
    required this.questions,
  });
}

final activeQuizSessionProvider =
    StateProvider<ActiveQuizSession?>((ref) => null);

// Service tạo câu hỏi AI & Từ vựng
class AiStudyService {
  static Stream<String> streamGenerateQuestions(
      NoteModel note, int count, DifficultyLevel difficulty) async* {
    final steps = [
      'Kết nối FastAPI Gateway (HTTPS)...',
      'Trích xuất ngữ cảnh từ "${note.title}"...',
      'Gọi mô hình LLM (Độ khó: ${difficulty.label})...',
      'Câu 1 — Đã sinh câu hỏi và 4 phương án A, B, C, D',
      'Câu 2 — Đang xác thực đáp án đúng & giải thích...',
      'Hoàn tất $count câu hỏi chuẩn JSON Schema!',
    ];
    for (final step in steps) {
      await Future.delayed(const Duration(milliseconds: 480));
      yield step;
    }
  }

  static List<QuestionModel> buildQuestionsFromNote(NoteModel note, int count) {
    final base = [
      QuestionModel(
        id: 'q1',
        questionText: 'Theo ghi chú "${note.title}", phát biểu nào sau đây chính xác nhất?',
        options: [
          note.keyTakeaway,
          'Không cần kiểm tra điều kiện dừng trong mọi trường hợp',
          'Chỉ áp dụng được khi thiết bị có kết nối Internet',
          'Dữ liệu luôn bị xóa sau khi tắt ứng dụng',
        ],
        correctIndex: 0,
        explanation: 'Nội dung trọng tâm của bài học nhấn mạnh: ${note.keyTakeaway}',
      ),
      QuestionModel(
        id: 'q2',
        questionText: 'Vòng lặp for trong Python thường được sử dụng để làm gì?',
        options: [
          'Duyệt tuần tự qua các phần tử của chuỗi, list, tuple hoặc range()',
          'Định nghĩa một lớp đối tượng mới',
          'Tạo kết nối trực tiếp tới Firebase Firestore',
          'Biên dịch mã nguồn sang tệp APK',
        ],
        correctIndex: 0,
        explanation: 'Vòng lặp for duyệt qua từng phần tử của một đối tượng iterable.',
      ),
      QuestionModel(
        id: 'q3',
        questionText: 'Sự khác biệt cốt lõi giữa List và Tuple là gì?',
        options: [
          'List bất biến, Tuple có thể chỉnh sửa',
          'List linh hoạt (mutable), Tuple bất biến (immutable)',
          'Tuple chỉ lưu trữ được kiểu số thực',
          'List không hỗ trợ truy xuất theo chỉ mục',
        ],
        correctIndex: 1,
        explanation: 'List dùng [] và thay đổi được phần tử; Tuple dùng () và cố định sau khi tạo.',
      ),
      QuestionModel(
        id: 'q4',
        questionText: 'Khi nào vòng lặp while dừng thực thi?',
        options: [
          'Khi biểu thức điều kiện trả về False hoặc gặp lệnh break',
          'Ngay sau lần lặp đầu tiên',
          'Khi gặp lệnh continue',
          'Khi bộ nhớ RAM đầy',
        ],
        correctIndex: 0,
        explanation: 'while tiếp tục chạy khi điều kiện là True và dừng khi điều kiện là False.',
      ),
      QuestionModel(
        id: 'q5',
        questionText: 'Độ phức tạp thời gian trung bình của thuật toán tìm kiếm nhị phân là bao nhiêu?',
        options: ['O(n²)', 'O(n)', 'O(log n)', 'O(n!)'],
        correctIndex: 2,
        explanation: 'Mỗi bước tìm kiếm nhị phân chia đôi không gian tìm kiếm nên độ phức tạp là O(log n).',
      ),
    ];
    return List.generate(count, (i) => base[i % base.length]);
  }

  static List<VocabItem> getAcademicVocab() => [
        VocabItem(
          word: 'Prerequisite',
          phonetic: '/ˌpriːˈrekwɪzɪt/',
          meaning: 'Điều kiện tiên quyết, kiến thức nền tảng bắt buộc',
          example: 'Data structures is a prerequisite for advanced algorithms.',
          options: [
            'Điều kiện tiên quyết',
            'Kết quả cuối cùng',
            'Sự trùng lặp dữ liệu',
            'Giao diện người dùng',
          ],
          correctIndex: 0,
        ),
        VocabItem(
          word: 'Immutable',
          phonetic: '/ɪˈmjuːtəbl/',
          meaning: 'Bất biến, không thể thay đổi trạng thái sau khi khởi tạo',
          example: 'In Python, a tuple is an immutable sequence type.',
          options: [
            'Có thể mở rộng',
            'Bất biến, không thể sửa đổi',
            'Chạy song song đa luồng',
            'Tự động đồng bộ hóa',
          ],
          correctIndex: 1,
        ),
        VocabItem(
          word: 'Heuristic',
          phonetic: '/hjʊˈrɪstɪk/',
          meaning: 'Phương pháp giải quyết vấn đề dựa trên kinh nghiệm thực nghiệm',
          example: 'A* search uses a heuristic function to guide pathfinding.',
          options: [
            'Thuật toán vét cạn',
            'Hàm ước lượng kinh nghiệm',
            'Cơ sở dữ liệu quan hệ',
            'Lỗi tràn bộ nhớ',
          ],
          correctIndex: 1,
        ),
      ];
}
