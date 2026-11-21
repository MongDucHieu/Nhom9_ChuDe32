/// Dich vu dieu phoi mot phien lam bai trac nghiem.
///
/// Chiu trach nhiem:
/// - Tao bo cau hoi (khong trung lap) theo che do lam bai.
/// - Xao tron thu tu cau hoi va thu tu dap an.
/// - Cham diem, tinh tong diem va luu ket qua vao lich su.
/// - Loc cau hoi theo ma khoi (block) va lay cau sai tu kho.
library;

import 'dart:math';

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/models/question.dart';
import '../repositories/history_repository.dart';
import '../repositories/question_repository.dart';

/// Che do lam bai.
enum QuizMode {
  /// Luyen tap: xem dap an va giai thich ngay sau moi cau.
  practice('practice'),

  /// Thi thu: khong xem dap an cho toi khi ket thuc bai.
  exam('exam');

  const QuizMode(this.key);

  /// Khoa luu tru, dung de ghi vao lich su.
  final String key;
}

/// Ket qua cham diem cua mot phien lam bai.
class QuizOutcome {
  /// Tao ket qua cham diem.
  const QuizOutcome({
    required this.correctCount,
    required this.wrongCount,
    required this.total,
    required this.wrongQuestionIds,
  });

  /// So cau tra loi dung.
  final int correctCount;

  /// So cau tra loi sai.
  final int wrongCount;

  /// Tong so cau.
  final int total;

  /// Danh sach ma cau sai.
  final List<String> wrongQuestionIds;

  /// Ty le dung (0..1).
  double get accuracy => total == 0 ? 0 : correctCount / total;

  /// Diem thang 10.
  double get score => accuracy * 10;
}

/// Dich vu quan ly vong doi cua mot phien lam bai.
class QuizService {
  /// Tao service voi cac repository can thiet.
  QuizService({
    required this.questionRepository,
    required this.historyRepository,
    Random? random,
  }) : _random = random ?? Random();

  /// Khoa truy cap cau hoi.
  final QuestionRepository questionRepository;

  /// Khoa truy cap lich su.
  final HistoryRepository historyRepository;

  final Random _random;

  /// Loi dung chung khi khong lay duoc bo cau hoi.
  static const AppError _questionsUnavailable = AppError.data(
    message: 'Không thể tải câu hỏi. Vui lòng thử lại sau.',
    code: 'questions_unavailable',
  );

  // ------------------------------------------------------------------
  // Tao bo cau hoi
  // ------------------------------------------------------------------

  /// Lay danh sach cau hoi cho mot phien luyen tap.
  ///
  /// [count] bang `null` nghia la lay toan bo bo cau hoi.
  Future<Result<List<Question>>> buildPracticeSet({int? count}) async {
    if (count == null) {
      return questionRepository.loadQuestions();
    }
    return questionRepository.getRandomQuestions(count);
  }

  /// Lay danh sach cau hoi cho che do thi.
  Future<Result<List<Question>>> buildExamSet({required int count}) async {
    return questionRepository.getRandomQuestions(count);
  }

  /// Lay danh sach cau hoi cho mot ma khoi [block] (1..20).
  ///
  /// [count] bang `null` nghia la lay toan bo cau hoi cua khoi.
  Future<Result<List<Question>>> buildBlockSet({
    required int block,
    int? count,
  }) async {
    final Result<List<Question>> all = await questionRepository.loadQuestions();
    final List<Question>? questions = all.valueOrNull;
    if (questions == null) {
      return Failure<List<Question>>(all.errorOrNull ?? _questionsUnavailable);
    }

    final List<Question> filtered = questions
        .where((Question q) => q.block == block)
        .toList(growable: false);
    if (filtered.isEmpty) {
      return const Failure<List<Question>>(
        AppError.notFound(
          message: 'Không tìm thấy câu hỏi nào thuộc khối này.',
          code: 'block_not_found',
        ),
      );
    }

    if (count == null || count >= filtered.length) {
      return Success<List<Question>>(filtered);
    }
    final List<Question> shuffled = List<Question>.of(filtered)..shuffle(_random);
    return Success<List<Question>>(
      shuffled.take(count).toList(growable: false),
    );
  }

  /// Lay danh sach cau hoi theo danh sach ma khoi [blocks].
  Future<Result<List<Question>>> buildMultiBlockSet({
    required List<int> blocks,
    int? count,
  }) async {
    if (blocks.isEmpty) {
      return const Success<List<Question>>(<Question>[]);
    }
    final Result<List<Question>> all = await questionRepository.loadQuestions();
    final List<Question>? questions = all.valueOrNull;
    if (questions == null) {
      return Failure<List<Question>>(all.errorOrNull ?? _questionsUnavailable);
    }

    final Set<int> wanted = blocks.toSet();
    final List<Question> filtered = questions
        .where((Question q) => wanted.contains(q.block))
        .toList(growable: false);
    if (filtered.isEmpty) {
      return const Failure<List<Question>>(
        AppError.notFound(
          message: 'Không tìm thấy câu hỏi nào thuộc các khối đã chọn.',
          code: 'block_not_found',
        ),
      );
    }

    if (count == null || count >= filtered.length) {
      return Success<List<Question>>(filtered);
    }
    final List<Question> shuffled = List<Question>.of(filtered)..shuffle(_random);
    return Success<List<Question>>(
      shuffled.take(count).toList(growable: false),
    );
  }

  /// Lay danh sach cau hoi tu kho [keyword].
  Future<Result<List<Question>>> searchQuestions(String keyword) async {
    return questionRepository.searchQuestions(keyword);
  }

  /// Lay danh sach cau hoi theo cap do [level].
  Future<Result<List<Question>>> getQuestionsByLevel(String level) async {
    return questionRepository.getQuestionsByLevel(level);
  }

  /// Lay mot cau hoi theo ma [codeId]; tra ve `null` neu khong ton tai.
  Future<Question?> getQuestionByCode(String codeId) async {
    final Result<Question> result =
        await questionRepository.loadQuestionByCode(codeId);
    return result.valueOrNull;
  }

  /// Lay danh sach cau sai da luu tu kho.
  Future<Result<List<Question>>> buildWrongRetrySet() async {
    final Result<List<String>> wrongIds =
        await historyRepository.getWrongQuestionIds();
    final List<String>? ids = wrongIds.valueOrNull;
    if (ids == null) {
      return Failure<List<Question>>(
        wrongIds.errorOrNull ?? _questionsUnavailable,
      );
    }
    final List<Question> questions = <Question>[];
    for (final String id in ids) {
      final Result<Question> result =
          await questionRepository.loadQuestionByCode(id);
      final Question? question = result.valueOrNull;
      if (question != null) questions.add(question);
    }
    return Success<List<Question>>(questions);
  }

  // ------------------------------------------------------------------
  // Xao tron
  // ------------------------------------------------------------------

  /// Xao tron thu tu cac cau hoi trong [questions] (khong trung lap).
  List<Question> shuffleQuestions(List<Question> questions) {
    final List<Question> shuffled = List<Question>.of(questions)..shuffle(_random);
    return shuffled;
  }

  /// Xao tron thu tu cac tuy chon cua [question], giu nguyen dap an dung.
  Question shuffleOptions(Question question) {
    final List<QuestionOption> options = List<QuestionOption>.of(question.options);
    options.shuffle(_random);
    return Question(
      id: question.id,
      number: question.number,
      viQuestion: question.viQuestion,
      enQuestion: question.enQuestion,
      options: options,
      answer: question.answer,
      block: question.block,
      answerTextVi: question.answerTextVi,
      explanationVi: question.explanationVi,
      explanationEn: question.explanationEn,
      code: question.code,
      level: question.level,
      levelVi: question.levelVi,
      topicVi: question.topicVi,
      topicEn: question.topicEn,
      tier: question.tier,
      importance: question.importance,
      source: question.source,
    );
  }

  /// Xao tron thu tu dap an cho tat ca cau hoi trong [questions].
  List<Question> shuffleAllOptions(List<Question> questions) {
    return questions.map(shuffleOptions).toList(growable: false);
  }

  // ------------------------------------------------------------------
  // Cham diem
  // ------------------------------------------------------------------

  /// Cham diem mot phien lam bai.
  ///
  /// [answers] la bang mã câu -> nhãn đáp án đã chọn. Câu không có trong
  /// [answers] hoặc trả lời sai đều tính là sai.
  QuizOutcome grade({
    required List<Question> questions,
    required Map<String, String> answers,
  }) {
    int correct = 0;
    final List<String> wrongIds = <String>[];
    for (final Question question in questions) {
      final String? selected = answers[question.id];
      if (selected != null && selected == question.answer) {
        correct++;
      } else {
        wrongIds.add(question.id);
      }
    }
    return QuizOutcome(
      correctCount: correct,
      wrongCount: wrongIds.length,
      total: questions.length,
      wrongQuestionIds: wrongIds,
    );
  }

  /// Tinh diem va luu ket qua vao lich su.
  Future<Result<QuizResult>> finalize({
    required List<Question> questions,
    required Map<String, String> answers,
    required QuizMode mode,
    required DateTime startedAt,
  }) async {
    final QuizOutcome outcome = grade(questions: questions, answers: answers);

    final int duration = DateTime.now().difference(startedAt).inSeconds;
    final QuizResult result = QuizResult(
      id: 'session-${DateTime.now().microsecondsSinceEpoch}',
      timestamp: DateTime.now(),
      totalQuestions: questions.length,
      correctCount: outcome.correctCount,
      mode: mode.key,
      durationSeconds: duration < 0 ? 0 : duration,
      wrongQuestionIds: outcome.wrongQuestionIds,
      answers: Map<String, String>.from(answers),
    );

    final Result<void> saved = await historyRepository.addResult(result);
    if (saved is Failure<void>) {
      return Failure<QuizResult>(saved.error);
    }
    return Success<QuizResult>(result);
  }

  /// Xoa mot cau khoi danh sach cau sai (sau khi nguoi dung on lai dung).
  Future<Result<void>> markWrongQuestionResolved(String codeId) async {
    return historyRepository.removeWrongQuestion(codeId);
  }
}
