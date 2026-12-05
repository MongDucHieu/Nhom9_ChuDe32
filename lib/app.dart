/// Gốc MaterialApp: cấp [LanguageProvider] + [AppStringsScope] + theme + HomeScreen.
library;

import 'dart:async';

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/datasources/supabase_config.dart';
import 'package:bilingual_quiz_app/data/repositories/settings_repository_impl.dart';
import 'package:bilingual_quiz_app/data/repositories/supabase_account_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/supabase_learning_repository.dart';
import 'package:bilingual_quiz_app/core/app_route_observer.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/repositories/settings_repository.dart';
import 'package:bilingual_quiz_app/ui/screens/auth_gate.dart';
import 'package:bilingual_quiz_app/ui/screens/backend_setup_screen.dart';
import 'package:bilingual_quiz_app/ui/theme/app_theme.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
// `material_ui` cũng export GlobalMaterialLocalizations nên ẩn bản trùng
// đi tránh ambiguous_import; dùng bản của material_ui cho nhất quán.
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Widget App: bọc [LanguageProvider] để toàn app dùng chung ngôn ngữ.
class App extends StatefulWidget {
  const App({super.key, this.repository});

  /// Repository cài đặt (mặc định dùng SharedPreferences thật).
  final SettingsRepository? repository;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  SupabaseLearningRepository? _learningRepository;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<AuthState>? _authSubscription;
  bool _syncInProgress = false;

  @override
  void initState() {
    super.initState();
    if (!SupabaseConfig.isConfigured) return;

    final client = SupabaseConfig.client;
    _learningRepository = SupabaseLearningRepository(client);
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (connectivity) {
        if (!connectivity.contains(ConnectivityResult.none)) {
          _syncPendingAttempts();
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Connectivity stream failed: $error');
        _showSyncMessage('Không theo dõi được kết nối mạng để đồng bộ.');
      },
    );
    _authSubscription = client.auth.onAuthStateChange.listen(
      (_) => _syncPendingAttempts(),
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Auth state stream failed: $error');
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncPendingAttempts();
    });
  }

  Future<void> _syncPendingAttempts() async {
    final repository = _learningRepository;
    if (_syncInProgress ||
        repository == null ||
        SupabaseConfig.client.auth.currentUser == null) {
      return;
    }

    _syncInProgress = true;
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) return;
      final result = await repository.syncPendingAttempts();
      result.when(
        ok: (synced) {
          if (synced > 0) {
            _showSyncMessage('Đã đồng bộ $synced lượt luyện tập.');
          }
        },
        err: (error) => _showSyncMessage(error.message),
      );
    } on Exception catch (error) {
      debugPrint('Offline attempt sync failed: $error');
      _showSyncMessage('Không đồng bộ được lượt làm bài. Sẽ thử lại sau.');
    } finally {
      _syncInProgress = false;
    }
  }

  void _showSyncMessage(String message) {
    _messengerKey.currentState?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    unawaited(_connectivitySubscription?.cancel());
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LanguageProvider>(
      create: (_) => LanguageProvider(
        settingsRepository:
            widget.repository ?? SettingsRepositoryImpl(const LocalStore()),
      )..load(),
      child: Consumer<LanguageProvider>(
        builder: (context, lang, _) {
          return AppStringsScope(
            strings: lang.strings,
            child: MaterialApp(
              scaffoldMessengerKey: _messengerKey,
              title: lang.strings.appTitle,
              theme: AppTheme.light,
              // Định dạng ngày/tháng/năm theo chuẩn Việt Nam (dd/MM/yyyy) cho
              // date picker, time picker và các hộp thoại hệ thống.
              locale: const Locale('vi', 'VN'),
              supportedLocales: const [
                Locale('vi', 'VN'),
                Locale('en', 'US'),
              ],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                // Cần đủ 3 delegate để hộp thoại Cupertino (date/time picker,
                // context menu) không báo cảnh báo thiếu bản dịch vi_VN.
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              // Giới hạn cỡ chữ hệ thống ở mức 1.3x để giao diện không vỡ
              // layout khi người dùng tăng cỡ chữ (accessibility) — vẫn cho phép
              // zoom thoải mái hơn mức mặc định.
              builder: (context, child) {
                final mediaQuery = MediaQuery.of(context);
                return MediaQuery(
                  data: mediaQuery.copyWith(
                    textScaler: mediaQuery.textScaler.clamp(
                      minScaleFactor: 0.85,
                      maxScaleFactor: 1.3,
                    ),
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              navigatorObservers: [appRouteObserver],
              home: SupabaseConfig.isConfigured
                  ? AuthGate(
                      repository: SupabaseAccountRepository(
                        SupabaseConfig.client,
                      ),
                      learningRepository: _learningRepository!,
                    )
                  : const BackendSetupScreen(),
              debugShowCheckedModeBanner: false,
            ),
          );
        },
      ),
    );
  }
}
