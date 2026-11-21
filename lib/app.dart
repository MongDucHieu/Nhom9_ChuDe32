/// Điểm khởi động của ứng dụng: cấu hình Provider, theme và MaterialApp.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/result.dart';
import 'data/datasources/local_store.dart';
import 'data/datasources/question_local_datasource.dart';
import 'data/models/quiz_result.dart';
import 'data/repositories/history_repository_impl.dart';
import 'data/repositories/question_repository_impl.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'l10n/app_strings.dart';
import 'logic/providers/language_provider.dart';
import 'logic/repositories/history_repository.dart';
import 'logic/repositories/question_repository.dart';
import 'logic/repositories/settings_repository.dart';
import 'logic/services/quiz_service.dart';
import 'logic/services/stats_service.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/app_theme.dart';

/// Trạng thái cài đặt của ứng dụng (không bao gồm ngôn ngữ).
///
/// Ngôn ngữ do [LanguageProvider] quản lý riêng để trách nhiệm rõ ràng.
class AppState extends ChangeNotifier {
  /// Tạo AppState với [settingsRepository].
  AppState({required this.settingsRepository}) : _settings = const AppSettings();

  /// Khoá lưu cài đặt.
  final SettingsRepository settingsRepository;

  AppSettings _settings;
  bool _initialized = false;

  /// Cài đặt hiện tại.
  AppSettings get settings => _settings;

  /// Đã khởi tạo xong cài đặt hay chưa.
  bool get initialized => _initialized;

  /// Có hiển thị nội dung tiếng Anh không.
  bool get showEnglish => _settings.showEnglish;

  /// Có hiển thị giải thích không.
  bool get showExplanations => _settings.showExplanations;

  /// Có xáo trộn đáp án không.
  bool get shuffleOptions => _settings.shuffleOptions;

  /// Có bật đếm ngược khi thi không.
  bool get examTimerEnabled => _settings.examTimerEnabled;

  /// Số câu của một bài thi.
  int get examQuestionCount => _settings.examQuestionCount;

  /// Số phút cho một bài thi.
  int get examDurationMinutes => _settings.examDurationMinutes;

  /// Số giây cho một bài thi.
  int get examDurationSeconds => _settings.examDurationMinutes * 60;

  /// Nạp cài đặt từ bộ nhớ cục bộ.
  Future<void> initialize() async {
    final Result<AppSettings> result = await settingsRepository.getSettings();
    final AppSettings? loaded = result.valueOrNull;
    if (loaded != null) {
      _settings = loaded;
    }
    _initialized = true;
    notifyListeners();
  }

  /// Cập nhật cài đặt và lưu lại.
  ///
  /// Ngôn ngữ do [LanguageProvider] quản lý riêng, nên khi lưu cài đặt ta
  /// luôn giữ lại ngôn ngữ đang có trong bộ nhớ để không ghi đè nhầm.
  Future<void> updateSettings(AppSettings settings) async {
    final Result<AppSettings> current = await settingsRepository.getSettings();
    final AppSettings? stored = current.valueOrNull;
    final String languageCode = stored?.languageCode ?? settings.languageCode;

    _settings = settings.copyWith(languageCode: languageCode);
    notifyListeners();
    await settingsRepository.saveSettings(_settings);
  }

  /// Đặt lại cài đặt về mặc định.
  Future<void> resetSettings() async {
    await settingsRepository.resetSettings();
    _settings = const AppSettings();
    notifyListeners();
  }
}

/// Cung cấp [AppStrings] cho toàn bộ cây widget theo ngôn ngữ hiện tại.
///
/// Dùng `context.watch<AppStrings>()` để màn hình tự cập nhật khi ngôn ngữ
/// đổi, hoặc `context.read<AppStrings>()` trong callback.
///
/// Widget này được đặt trong `MaterialApp.builder` nên **mọi route** (kể cả
/// route được đẩy lên bằng `Navigator.push`) đều đọc được chuỗi.
class AppStringsScope extends StatelessWidget {
  /// Tạo scope với [child].
  const AppStringsScope({super.key, required this.child});

  /// Widget con cần truy cập chuỗi.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (BuildContext context, LanguageProvider provider, Widget? child) {
        return Provider<AppStrings>.value(
          value: provider.strings,
          child: child,
        );
      },
      child: child,
    );
  }
}

/// Widget gốc của ứng dụng.
class BilingualQuizApp extends StatelessWidget {
  /// Tạo BilingualQuizApp.
  const BilingualQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        Provider<LocalStore>(
          create: (_) => LocalStore(),
          lazy: false,
        ),
        Provider<QuestionLocalDataSource>(
          create: (_) => QuestionLocalDataSource(),
          lazy: false,
        ),
        Provider<QuestionRepository>(
          create: (BuildContext context) => QuestionRepositoryImpl(
            dataSource: context.read<QuestionLocalDataSource>(),
          ),
          lazy: false,
        ),
        Provider<HistoryRepository>(
          create: (BuildContext context) => HistoryRepositoryImpl(
            store: context.read<LocalStore>(),
          ),
          lazy: false,
        ),
        Provider<SettingsRepository>(
          create: (BuildContext context) => SettingsRepositoryImpl(
            store: context.read<LocalStore>(),
          ),
          lazy: false,
        ),
        Provider<QuizService>(
          create: (BuildContext context) => QuizService(
            questionRepository: context.read<QuestionRepository>(),
            historyRepository: context.read<HistoryRepository>(),
          ),
          lazy: false,
        ),
        Provider<StatsService>(
          create: (BuildContext context) => StatsService(
            historyRepository: context.read<HistoryRepository>(),
            questionRepository: context.read<QuestionRepository>(),
          ),
          lazy: false,
        ),
        ChangeNotifierProvider<AppState>(
          create: (BuildContext context) => AppState(
            settingsRepository: context.read<SettingsRepository>(),
          )..initialize(),
          lazy: false,
        ),
        ChangeNotifierProvider<LanguageProvider>(
          create: (BuildContext context) => LanguageProvider(
            settingsRepository: context.read<SettingsRepository>(),
          )..load(),
          lazy: false,
        ),
      ],
      child: Consumer2<AppState, LanguageProvider>(
        builder: (
          BuildContext context,
          AppState appState,
          LanguageProvider languageProvider,
          Widget? child,
        ) {
          final AppStrings strings = languageProvider.strings;
          return MaterialApp(
            title: strings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.system,
            locale: Locale(languageProvider.languageCode),
            builder: (BuildContext context, Widget? child) {
              // Đặt scope ở trên Navigator để mọi route đều đọc được chuỗi.
              return AppStringsScope(
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
