/// Provider quản lý phòng Thi thử có đếm giờ (tầng Logic).
///
/// Tuân thủ quy tắc: KHÔNG chạy timer trong build(), có dispose() hủy Timer.
library;

import 'dart:async';

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/exit_event.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/repositories/live_exam_monitoring_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_repository.dart';
import 'package:bilingual_quiz_app/logic/services/quiz_service.dart';
import 'package:flutter/foundation.dart';

/// Quản lý trạng thái thi thử: sinh đề, đếm ngược thời gian, tự nộp khi hết giờ.
class ExamProvider extends ChangeNotifier {
  ExamProvider({
    required this.questionRepository,
    QuizService? quizService,
    this.historyRepository,
    this.attemptSaver,
    this.liveAttemptStarter,
    this.exitEventReporter,
  }) : _quizService = quizService ?? QuizService(questionRepository);

  /// Nguồn câu hỏi.
  final QuestionRepository questionRepository;

  /// Service sinh đề ngẫu nhiên và chấm điểm.
  final QuizService _quizService;

  /// Nơi lưu kết quả thi thử.
  final HistoryRepository? historyRepository;
  final Future<Result<QuizResult?>> Function(
    QuizResult result,
    List<Question> questions,
    Map<int, String> answers,
  )?
  attemptSaver;
  final Future<Result<void>> Function(String roomId)? liveAttemptStarter;
  final Future<Result<LiveExamStatus>> Function(
    String roomId,
    String eventType,
  )?
  exitEventReporter;

  Timer? _timer;
  int _remainingSeconds = 0;
  int _initialDurationSeconds = 0;
  bool _isLoading = false;
  String? _errorMessage;
  List<Question> _questions = const [];
  int _currentIndex = 0;
  final Map<int, String> _userAnswers = {};
  bool _isSubmitted = false;
  bool _isTimeUp = false;
  bool _isFinalizing = false;
  bool _isLocked = false;
  bool _disposed = false;
  DateTime? _lastExitEventAt;
  QuizResult? _result;
  final List<ExamExitEvent> _exitEvents = [];
  String? _roomId;
  String? _studentId;
  String? _studentName;
  String? _examId;
  String? _persistenceError;

  /// true nếu đang nạp đề thi.
  bool get isLoading => _isLoading;

  /// Thông điệp lỗi nếu có.
  String? get errorMessage => _errorMessage;

  /// true nếu gặp lỗi khi sinh đề thi.
  bool get hasError => _errorMessage != null;

  /// true nếu không có câu hỏi nào sau khi tải.
  bool get isEmpty => !_isLoading && _questions.isEmpty;

  /// Danh sách câu hỏi trong đề thi.
  List<Question> get questions => _questions;

  /// Tổng số câu trong đề thi.
  int get totalQuestions => _questions.length;

  /// Chỉ số câu hỏi hiện tại.
  int get currentIndex => _currentIndex;

  /// Đáp án người dùng đã chọn.
  Map<int, String> get userAnswers => Map.unmodifiable(_userAnswers);

  /// true nếu bài thi đã được nộp.
  bool get isSubmitted => _isSubmitted;
  bool get isFinalizing => _isFinalizing;
  bool get isLocked => _isLocked;

  /// true nếu bài thi kết thúc do hết thời gian làm bài.
  bool get isTimeUp => _isTimeUp;

  /// true nếu thời gian làm bài còn <= 60 giây (báo sắp hết giờ).
  bool get isWarning => _remainingSeconds > 0 && _remainingSeconds <= 60;

  /// Kết quả sau khi nộp bài thi.
  QuizResult? get result => _result;

  /// Số giây còn lại của bài thi.
  int get remainingSeconds => _remainingSeconds;

  /// Thời gian ban đầu của ca thi (tính bằng giây).
  int get initialDurationSeconds => _initialDurationSeconds;

  /// Thời gian đã trôi qua kể từ khi bắt đầu thi.
  int get elapsedSeconds => _initialDurationSeconds - _remainingSeconds;

  /// Các lần app/rộng cửa sổ rời foreground trong lượt thi.
  List<ExamExitEvent> get exitEvents => List.unmodifiable(_exitEvents);

  String? get persistenceError => _persistenceError;

  /// Câu hỏi hiện tại đang xem.
  Question? get currentQuestion =>
      (_questions.isNotEmpty &&
          _currentIndex >= 0 &&
          _currentIndex < _questions.length)
      ? _questions[_currentIndex]
      : null;

  /// Lấy đáp án đã chọn của một câu hỏi.
  String? selectedAnswerFor(int questionNumber) => _userAnswers[questionNumber];

  /// Định dạng mm:ss hiển thị đồng hồ đếm ngược trên giao diện.
  String get formattedRemainingTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Khởi động bài thi thử (gọi từ sự kiện của người dùng, KHÔNG gọi trong build()).
  Future<void> startExam({
    int count = 20,
    int durationSeconds = 15 * 60,
    int? block,
    String? roomId,
    String? examId,
    String? studentId,
    String? studentName,
    List<Question>? questionOverride,
  }) async {
    _stopTimer();
    _isLoading = true;
    _errorMessage = null;
    _isSubmitted = false;
    _isTimeUp = false;
    _isLocked = false;
    _currentIndex = 0;
    _userAnswers.clear();
    _result = null;
    _persistenceError = null;
    _exitEvents.clear();
    _lastExitEventAt = null;
    _roomId = roomId;
    _examId = examId;
    _studentId = studentId;
    _studentName = studentName;
    _initialDurationSeconds = durationSeconds;
    _remainingSeconds = durationSeconds;
    notifyListeners();

    if (questionOverride != null) {
      _questions = List.unmodifiable(questionOverride);
      _isLoading = false;
      await _activateExam();
      notifyListeners();
      return;
    }

    final res = await _quizService.buildQuiz(count: count, block: block);
    if (res case Ok<List<Question>>(:final value)) {
      _questions = value;
      _isLoading = false;
      await _activateExam();
    } else if (res case Err<List<Question>>(:final error)) {
      _questions = const [];
      _errorMessage = error.message;
      _isLoading = false;
    }
    notifyListeners();
  }

  Future<void> _activateExam() async {
    if (_roomId != null && liveAttemptStarter != null) {
      final result = await liveAttemptStarter!(_roomId!);
      if (result case Err<void>(:final error)) {
        _errorMessage = error.message;
        return;
      }
    }
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _remainingSeconds = 0;
        _isTimeUp = true;
        _stopTimer();
        submitExam();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Tạm dừng đếm giờ (khi app chuyển vào nền).
  void pause() {
    _stopTimer();
    notifyListeners();
  }

  /// Ghi nhận một sự kiện rời foreground theo thông tin nền tảng cung cấp.
  void recordExitEvent(String type) {
    if (_isSubmitted || _questions.isEmpty) return;
    final now = DateTime.now();
    if (_lastExitEventAt != null &&
        now.difference(_lastExitEventAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastExitEventAt = now;
    _exitEvents.add(
      ExamExitEvent(type: type, occurredAtIso: now.toIso8601String()),
    );
    if (_roomId != null && exitEventReporter != null) {
      unawaited(_reportExitEvent(_roomId!, type));
    }
  }

  Future<void> _reportExitEvent(String roomId, String type) async {
    try {
      final result = await exitEventReporter!(roomId, type);
      if (_disposed) return;
      result.when(
        ok: (status) {
          if (status.locked) {
            _isLocked = true;
            _stopTimer();
          }
        },
        err: (error) => _persistenceError = error.message,
      );
      notifyListeners();
    } on Exception catch (error) {
      if (_disposed) return;
      _persistenceError = 'Không thể ghi nhận sự kiện rời màn hình: $error';
      notifyListeners();
    }
  }

  /// Tiếp tục đếm giờ (khi app quay lại foreground).
  void resume() {
    if (_isSubmitted || _remainingSeconds <= 0 || _timer != null) return;
    _startTimer();
  }

  /// Chọn đáp án cho câu hỏi.
  void selectAnswer(int questionNumber, String choice) {
    if (_isSubmitted) return;
    _userAnswers[questionNumber] = choice;
    notifyListeners();
  }

  /// Chuyển câu hỏi kế tiếp.
  void nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  /// Quay lại câu hỏi trước.
  void previousQuestion() {
    if (_currentIndex > 0) {
      _currentIndex--;
      notifyListeners();
    }
  }

  /// Chuyển đến vị trí câu hỏi cụ thể.
  void goToQuestion(int index) {
    if (index >= 0 && index < _questions.length && index != _currentIndex) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  /// Nộp bài thi thử và lưu kết quả vào lịch sử.
  Future<QuizResult> submitExam() async {
    if (_isSubmitted && _result != null) return _result!;

    _stopTimer();
    final res = _quizService.grade(_questions, _userAnswers, mode: 'exam');
    var gradedResult = QuizResult(
      id: res.id,
      dateIso: res.dateIso,
      mode: res.mode,
      total: res.total,
      correct: res.correct,
      questionNumbers: res.questionNumbers,
      wrongNumbers: res.wrongNumbers,
      durationSeconds: elapsedSeconds,
      roomId: _roomId,
      examId: _examId,
      studentId: _studentId,
      studentName: _studentName,
      exitEvents: List.unmodifiable(_exitEvents),
      selectedAnswers: Map.unmodifiable(_userAnswers),
    );
    _result = gradedResult;
    _isSubmitted = true;
    _isFinalizing = historyRepository != null || attemptSaver != null;
    notifyListeners();

    if (attemptSaver != null) {
      final saved = await attemptSaver!(
        gradedResult,
        List.unmodifiable(_questions),
        Map.unmodifiable(_userAnswers),
      );
      saved.when(
        ok: (serverResult) {
          if (serverResult != null) gradedResult = serverResult;
          _result = gradedResult;
          _persistenceError = null;
        },
        err: (error) => _persistenceError = error.message,
      );
      notifyListeners();
    }
    if (historyRepository != null) {
      final saved = await historyRepository!.addResult(gradedResult);
      if (saved case Err<void>(:final error)) {
        _persistenceError ??= error.message;
      }
    }
    _isFinalizing = false;
    notifyListeners();
    return gradedResult;
  }

  /// Hủy tài nguyên và Timer khi provider bị dispose.
  @override
  void dispose() {
    _disposed = true;
    _stopTimer();
    _userAnswers.clear();
    super.dispose();
  }
}
