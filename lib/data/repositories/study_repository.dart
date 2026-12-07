import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/study_models.dart';

class StudyRepository {
  final List<SubjectModel> _subjects = [
    SubjectModel(
      id: 'py',
      name: 'Lập trình Python',
      subtitle: '12 ghi chú • 4 bộ câu hỏi',
      noteCount: 12,
    ),
    SubjectModel(
      id: 'math',
      name: 'Toán cao cấp',
      subtitle: '8 ghi chú • 2 bộ câu hỏi',
      noteCount: 8,
    ),
    SubjectModel(
      id: 'dsa',
      name: 'Cấu trúc dữ liệu',
      subtitle: '15 ghi chú • 6 bộ câu hỏi',
      noteCount: 15,
    ),
    SubjectModel(
      id: 'eng',
      name: 'Tiếng Anh',
      subtitle: '10 ghi chú • 3 bộ câu hỏi',
      noteCount: 10,
    ),
  ];

  final List<NoteModel> _notes = [
    NoteModel(
      id: 'n1',
      subjectId: 'py',
      subjectName: 'Lập trình Python',
      title: 'Vòng lặp và câu điều kiện',
      content:
          'Vòng lặp for dùng để duyệt qua các phần tử của chuỗi, danh sách (list), tuple hoặc range(). '
          'Vòng lặp while tiếp tục thực thi khối lệnh chừng nào điều kiện kiểm tra còn đúng (True). '
          'Câu lệnh break dùng để thoát ngay khỏi vòng lặp, trong khi continue bỏ qua lần lặp hiện tại.',
      isSynced: true,
    ),
    NoteModel(
      id: 'n2',
      subjectId: 'py',
      subjectName: 'Lập trình Python',
      title: 'Sự khác biệt giữa List và Tuple',
      content:
          'List là cấu trúc dữ liệu linh hoạt (mutable), cho phép thêm, sửa, xóa phần tử sau khi khởi tạo bằng cặp ngoặc vuông []. '
          'Tuple là bất biến (immutable), sử dụng ngoặc tròn () và tối ưu bộ nhớ hơn.',
      isSynced: false,
    ),
  ];

  final List<QuizResultModel> _history = [];

  List<SubjectModel> getSubjects() => List.unmodifiable(_subjects);

  void addSubject(String name, String subtitle) {
    _subjects.add(SubjectModel(
      id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      subtitle: subtitle,
      noteCount: 0,
    ));
  }

  List<NoteModel> getNotes([String? subjectId]) {
    if (subjectId == null) return List.unmodifiable(_notes);
    return _notes.where((n) => n.subjectId == subjectId).toList();
  }

  void addNote(String subjectId, String subjectName, String title, String content) {
    _notes.insert(
      0,
      NoteModel(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        subjectId: subjectId,
        subjectName: subjectName,
        title: title,
        content: content,
        isSynced: false,
      ),
    );
  }

  Stream<String> streamGenerateQuestions(
      NoteModel note, int count, DifficultyLevel difficulty) async* {
    final steps = [
      'Đang kết nối FastAPI Gateway...',
      'Đang phân tích ghi chú "${note.title}"...',
      'Đang tạo câu hỏi trắc nghiệm (${difficulty.label})...',
      'Câu 1 — Đã tạo xong cấu trúc 4 đáp án',
      'Câu 2 — Đang hoàn thiện lời giải thích...',
      'Hoàn tất $count câu hỏi chuẩn JSON Schema!',
    ];
    for (final s in steps) {
      await Future.delayed(const Duration(milliseconds: 550));
      yield s;
    }
  }

  List<QuestionModel> getPythonQuizQuestions(int count) {
    final pool = [
      QuestionModel(
        id: 'q1',
        questionText: 'Vòng lặp for dùng để làm gì trong Python?',
        options: [
          'Duyệt qua các phần tử của một chuỗi hoặc danh sách',
          'Khai báo một hàm mới',
          'Xử lý ngoại lệ try-except',
          'Kết nối cơ sở dữ liệu SQLite',
        ],
        correctIndex: 0,
        explanation:
            'Vòng lặp for duyệt tuần tự qua từng phần tử của iterable như list, tuple, string hoặc range().',
      ),
      QuestionModel(
        id: 'q2',
        questionText: 'Khi nào vòng lặp while kết thúc?',
        options: [
          'Ngay sau lần chạy đầu tiên',
          'Khi điều kiện kiểm tra trả về False hoặc gặp lệnh break',
          'Khi biến đếm đạt giá trị 10',
          'Không bao giờ kết thúc',
        ],
        correctIndex: 1,
        explanation:
            'Vòng lặp while kiểm tra điều kiện trước mỗi lần lặp; khi điều kiện là False vòng lặp sẽ dừng.',
      ),
      QuestionModel(
        id: 'q3',
        questionText: 'Hàm range(4) sẽ tạo ra dãy số nào?',
        options: ['1, 2, 3, 4', '0, 1, 2, 3', '0, 1, 2, 3, 4', '1, 2, 3'],
        correctIndex: 1,
        explanation: 'range(n) bắt đầu từ 0 và dừng ở n - 1, tức 0, 1, 2, 3.',
      ),
      QuestionModel(
        id: 'q4',
        questionText: 'Sự khác biệt chính giữa List và Tuple là gì?',
        options: [
          'List bất biến, Tuple có thể thay đổi',
          'List linh hoạt (mutable), Tuple bất biến (immutable)',
          'Tuple chỉ chứa số nguyên',
          'List không hỗ trợ chỉ mục (index)',
        ],
        correctIndex: 1,
        explanation:
            'List có thể thêm/sửa/xóa phần tử, còn Tuple không thể chỉnh sửa sau khi tạo.',
      ),
      QuestionModel(
        id: 'q5',
        questionText: 'Lệnh nào dùng để bỏ qua lần lặp hiện tại và sang vòng tiếp theo?',
        options: ['break', 'pass', 'continue', 'return'],
        correctIndex: 2,
        explanation:
            'continue nhảy sang chu kỳ lặp kế tiếp, còn break thoát hẳn khỏi vòng lặp.',
      ),
    ];
    return List.generate(count, (i) => pool[i % pool.length]);
  }

  void saveResult(QuizResultModel result) => _history.insert(0, result);
  List<QuizResultModel> getHistory() => List.unmodifiable(_history);

  List<FlashcardModel> getFlashcards() => [
        FlashcardModel(
          id: 'fc1',
          front: 'List và Tuple khác nhau thế nào?',
          back: 'List linh hoạt (mutable), có thể thêm, sửa, xóa phần tử. Tuple bất biến (immutable).',
          hint: 'Chạm để lật xem đáp án',
        ),
        FlashcardModel(
          id: 'fc2',
          front: 'Offline-First Architecture',
          back: 'Lưu dữ liệu cục bộ trên SQLite/Drift trước, tự động đồng bộ lên Firebase Firestore khi có mạng.',
          hint: 'Chạm để lật xem đáp án',
        ),
        FlashcardModel(
          id: 'fc3',
          front: 'Server-Sent Events (SSE)',
          back: 'Giao thức stream dữ liệu thời gian thực từ FastAPI về Flutter qua kết nối HTTP.',
          hint: 'Chạm để lật xem đáp án',
        ),
      ];
}

final studyRepositoryProvider = Provider<StudyRepository>((ref) => StudyRepository());
