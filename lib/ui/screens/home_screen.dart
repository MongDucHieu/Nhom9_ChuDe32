/// Màn hình chính: menu 4 chế độ lớn + cài đặt, hỗ trợ 3 trạng thái Loading/Error/Empty (Giao diện hiện đại).
library;

import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/ui/screens/exam_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/practice_setup_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/settings_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/stats_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/wrong_retry_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/exam_room_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/role_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/tutor_screen.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:bilingual_quiz_app/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// Trang chủ: 4 nút lớn >= 48dp + nút Cài đặt, bố cục cuộn tương thích màn hình nhỏ (320dp) và tablet.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.isLoading = false,
    this.errorMessage,
    this.isEmpty = false,
    this.onRetry,
    this.onBackToHome,
    this.offlineMode = false,
  });

  /// Trạng thái đang tải dữ liệu.
  const HomeScreen.loading({
    super.key,
    this.onBackToHome,
    this.offlineMode = false,
  }) : isLoading = true,
       errorMessage = null,
       isEmpty = false,
       onRetry = null;

  /// Trạng thái lỗi tải dữ liệu với lối ra Thử lại & Về trang chủ.
  const HomeScreen.error({
    super.key,
    required String message,
    this.onRetry,
    this.onBackToHome,
    this.offlineMode = false,
  }) : isLoading = false,
       errorMessage = message,
       isEmpty = false;

  /// Trạng thái dữ liệu rỗng.
  const HomeScreen.empty({
    super.key,
    this.onRetry,
    this.onBackToHome,
    this.offlineMode = false,
  }) : isLoading = false,
       errorMessage = null,
       isEmpty = true;

  /// Cờ hiển thị trạng thái Loading.
  final bool isLoading;

  /// Thông điệp lỗi khi nạp dữ liệu.
  final String? errorMessage;

  /// Cờ hiển thị trạng thái Empty.
  final bool isEmpty;

  /// Callback cho hành động Thử lại.
  final VoidCallback? onRetry;

  /// Callback cho hành động Về trang chủ.
  final VoidCallback? onBackToHome;
  final bool offlineMode;

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);

    // 1. Trạng thái Đang tải (Loading)
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(s.appTitle)),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LoadingView(message: s.loading),
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: onBackToHome ?? () => _resetToHome(context),
                    icon: const Icon(Icons.home_rounded),
                    label: Text(s.backToHome),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. Trạng thái Lỗi (Error)
    if (errorMessage != null && errorMessage!.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(s.appTitle)),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ErrorView(
                  message: errorMessage!,
                  onRetry: onRetry ?? () {},
                  retryLabel: s.retry,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: onBackToHome ?? () => _resetToHome(context),
                    icon: const Icon(Icons.home_rounded),
                    label: Text(s.backToHome),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 3. Trạng thái Dữ liệu rỗng (Empty)
    if (isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(s.appTitle)),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                EmptyView(
                  message: s.emptyBody,
                  actionLabel: s.retry,
                  onAction: onRetry,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: onBackToHome ?? () => _resetToHome(context),
                    icon: const Icon(Icons.home_rounded),
                    label: Text(s.backToHome),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 4. Trạng thái chuẩn: Hero card + 4 nút lớn >= 48dp + nút Cài đặt
    return Scaffold(
      appBar: AppBar(
        title: Text(s.appTitle),
        actions: [
          if (!offlineMode)
            IconButton(
              tooltip: 'Phòng thi',
              icon: const Icon(Icons.meeting_room_rounded),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ExamRoomScreen())),
            ),
          IconButton(
            tooltip: 'Gia sư AI',
            icon: const Icon(Icons.smart_toy_rounded),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const TutorScreen())),
          ),
          if (!offlineMode)
            IconButton(
              tooltip: 'Vai trò',
              icon: const Icon(Icons.person_outline),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const RoleScreen())),
            ),
          IconButton(
            tooltip: s.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppStyles.maxReadingWidth),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            children: [
              // Hero kiểu "tạp chí học thuật": nền giấy, đường viền mảnh,
              // một gạch accent ở trên — không gradient nặng, không đổ bóng dày.
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: AppColors.hairline,
                    width: AppBorder.hairline,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gạch accent mảnh làm điểm nhấn, thay cho gradient.
                    Container(
                      width: 44,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: AppColors.accentSoft,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            color: AppColors.accentInk,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(
                                AppRadius.sm,
                              ),
                              border: Border.all(color: AppColors.hairline),
                            ),
                            child: Text(
                              '300 CÂU · 20 KHỐI',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.inkSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      s.appTitle,
                      style: AppText.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      s.homeSubtitle,
                      style: AppText.bodySmall,
                    ),
                  ],
                ),
              ),

              // Nút 1: Luyện tập (>= 48dp)
              _MenuButton(
                icon: Icons.sports_esports_rounded,
                label: s.practice,
                backgroundColor: AppColors.accent,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PracticeSetupScreen(),
                  ),
                ),
              ),

              // Nút 2: Thi thử (>= 48dp)
              _MenuButton(
                icon: Icons.timer_rounded,
                label: s.exam,
                backgroundColor: AppColors.accent,
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const ExamScreen())),
              ),

              // Nút 3: Làm lại câu sai (>= 48dp)
              _MenuButton(
                icon: Icons.replay_rounded,
                label: s.wrongRetry,
                backgroundColor: AppColors.accent,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const WrongRetryScreen()),
                ),
              ),

              // Nút 4: Thống kê (>= 48dp)
              _MenuButton(
                icon: Icons.bar_chart_rounded,
                label: s.stats,
                backgroundColor: AppColors.accent,
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const StatsScreen())),
              ),

              const SizedBox(height: 6),

              // Nút Cài đặt (>= 48dp)
              _MenuButton(
                icon: Icons.settings_rounded,
                label: s.settings,
                isSecondary: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _resetToHome(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}

/// Nút menu to, chiều cao tối thiểu 56dp (>= 48dp) theo tiêu chuẩn accessibility.
class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.isSecondary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final bool isSecondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        height: 56,
        child: isSecondary
            ? OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  side: const BorderSide(
                    color: AppColors.hairline,
                    width: AppBorder.hairline,
                  ),
                  foregroundColor: AppColors.inkSecondary,
                  backgroundColor: AppColors.surface,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: onTap,
                icon: Icon(icon, size: 22),
                label: Text(label),
              )
            : ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  backgroundColor: backgroundColor ?? AppColors.accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: onTap,
                icon: Icon(icon, size: 22),
                label: Text(label),
              ),
      ),
    );
  }
}
