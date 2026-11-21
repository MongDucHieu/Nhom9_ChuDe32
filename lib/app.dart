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
import 'logic/repositories/history_repository.dart';
import 'logic/repositories/question_repository.dart';
import 'logic/repositories/settings_repository.dart';
import 'logic/services/quiz_service.dart';
import 'logic/services/stats_service.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/app_theme.dart';

/// Trạng thái toàn cục của ứng dụng (ngôn ngữ, cài đặt, trạng thái tải).
class AppState extends ChangeNotifier {
  /// Tạo AppState với [settingsRepository].
  AppState({required this.settingsRepository})
      : _settings = const AppSettings();

  /// Khoá lưu cài đặt.
  final SettingsRepository settingsRepository;

  AppSettings _settings;
  bool _initialized = false;

  /// Cài đặt hiện tại.
  AppSettings get settings => _settings;

  /// Đã khởi tạo xong cài đặt hay chưa.
  bool get initialized => _initialized;

  /// Ngôn ngữ hiện tại.
  AppLanguage get language => AppLanguage.fromCode(_settings.languageCode);

  /// Bộ chuỗi hiển thị theo ngôn ngữ hiện tại.
  AppStrings get strings => AppStrings(language);

  /// Có hiển thị nội dung tiếng Anh không.
  bool get showEnglish => _settings.showEnglish;

  /// Có hiển thị giải thích không.
  bool get showExplanations => _settings.showExplanations;

  /// Có xáo trộn đáp án không.
  bool get shuffleOptions => _settings.shuffleOptions;

  /// Có bật đếm ngược khi thi không.
  bool get examTimerEnabled => _settings.examTimerEnabled;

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

  /// Đổi ngôn ngữ và lưu lại.
  Future<void> setLanguage(AppLanguage language) async {
    if (_settings.languageCode == language.code) return;
    _settings = _settings.copyWith(languageCode: language.code);
    notifyListeners();
    await settingsRepository.saveSettings(_settings);
  }

  /// Cập nhật cài đặt và lưu lại.
  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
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
          ),
          lazy: false,
        ),
        ChangeNotifierProvider<AppState>(
          create: (BuildContext context) => AppState(
            settingsRepository: context.read<SettingsRepository>(),
          )..initialize(),
          lazy: false,
        ),
      ],
      child: Consumer<AppState>(
        builder: (BuildContext context, AppState state, Widget? child) {
          return MaterialApp(
            title: state.strings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.system,
            locale: Locale(state.language.code),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
