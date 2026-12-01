/// Màn hình Cài đặt cấu hình Luyện tập: Chọn khối kiến thức (1..20) và số lượng câu hỏi (10/20/30/50) (Giao diện hiện đại).
library;

import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/ui/screens/practice_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Cấu trúc thông tin của một khối kiến thức trong 20 khối.
class PracticeBlockItem {
  const PracticeBlockItem({
    required this.number,
    required this.titleVi,
    required this.titleEn,
    required this.count,
  });

  final int number;
  final String titleVi;
  final String titleEn;
  final int count;

  String title(AppLang lang) => lang == AppLang.en
      ? titleEn
      : (lang == AppLang.both ? '$titleVi / $titleEn' : titleVi);
}

/// Màn hình chọn khối câu hỏi và số lượng câu luyện tập.
class PracticeSetupScreen extends StatefulWidget {
  const PracticeSetupScreen({super.key});

  /// Danh sách 20 khối kiến thức chuẩn trích từ flutter_300_questions.json.
  static const List<PracticeBlockItem> allBlocks = [
    PracticeBlockItem(
      number: 1,
      titleVi: 'Ngôn ngữ Dart',
      titleEn: 'The Dart language',
      count: 20,
    ),
    PracticeBlockItem(
      number: 2,
      titleVi: 'Môi trường và công cụ',
      titleEn: 'Environment and tools',
      count: 22,
    ),
    PracticeBlockItem(
      number: 3,
      titleVi: 'Cách Flutter hoạt động',
      titleEn: 'How Flutter works',
      count: 18,
    ),
    PracticeBlockItem(
      number: 4,
      titleVi: 'Bố cục và cuộn',
      titleEn: 'Layout and scrolling',
      count: 20,
    ),
    PracticeBlockItem(
      number: 5,
      titleVi: 'Thiết kế và giao diện chung',
      titleEn: 'Design and theming',
      count: 15,
    ),
    PracticeBlockItem(
      number: 6,
      titleVi: 'Thích ứng và co giãn',
      titleEn: 'Adaptive and responsive design',
      count: 15,
    ),
    PracticeBlockItem(
      number: 7,
      titleVi: 'Tương tác và biểu mẫu',
      titleEn: 'Interactivity and forms',
      count: 15,
    ),
    PracticeBlockItem(
      number: 8,
      titleVi: 'Tài nguyên và đa phương tiện',
      titleEn: 'Assets and media',
      count: 10,
    ),
    PracticeBlockItem(
      number: 9,
      titleVi: 'Điều hướng',
      titleEn: 'Navigation and routing',
      count: 15,
    ),
    PracticeBlockItem(
      number: 10,
      titleVi: 'Hoạt ảnh',
      titleEn: 'Animations',
      count: 15,
    ),
    PracticeBlockItem(
      number: 11,
      titleVi: 'Trợ năng và đa ngôn ngữ',
      titleEn: 'Accessibility and internationalization',
      count: 10,
    ),
    PracticeBlockItem(
      number: 12,
      titleVi: 'Quản lý trạng thái',
      titleEn: 'State management',
      count: 20,
    ),
    PracticeBlockItem(
      number: 13,
      titleVi: 'Dữ liệu và backend',
      titleEn: 'Data and backend',
      count: 15,
    ),
    PracticeBlockItem(
      number: 14,
      titleVi: 'Kiến trúc ứng dụng',
      titleEn: 'App architecture',
      count: 15,
    ),
    PracticeBlockItem(
      number: 15,
      titleVi: 'Gói và plugin',
      titleEn: 'Packages and plugins',
      count: 15,
    ),
    PracticeBlockItem(
      number: 16,
      titleVi: 'Kiểm thử và gỡ lỗi',
      titleEn: 'Testing and debugging',
      count: 15,
    ),
    PracticeBlockItem(
      number: 17,
      titleVi: 'Hiệu năng',
      titleEn: 'Performance',
      count: 15,
    ),
    PracticeBlockItem(
      number: 18,
      titleVi: 'Tích hợp nền tảng và mã gốc',
      titleEn: 'Platform integration and native interop',
      count: 10,
    ),
    PracticeBlockItem(
      number: 19,
      titleVi: 'Triển khai',
      titleEn: 'Deployment',
      count: 10,
    ),
    PracticeBlockItem(
      number: 20,
      titleVi: 'AI trong Flutter',
      titleEn: 'AI in Flutter',
      count: 10,
    ),
  ];

  @override
  State<PracticeSetupScreen> createState() => _PracticeSetupScreenState();
}

class _PracticeSetupScreenState extends State<PracticeSetupScreen> {
  int? _selectedBlock;
  int _selectedCount = 10;
  final List<int> _countOptions = const [10, 20, 30, 50];

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    final lang = context.watch<LanguageProvider>().language;
    final isBilingual = lang == AppLang.both;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isBilingual ? 'Thiết lập luyện tập / Practice Setup' : s.practice,
        ),
        leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            children: [
              // Header Card giới thiệu
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Color(0xFF2563EB),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isBilingual
                                ? 'Tuỳ chỉnh bài luyện tập'
                                : 'Thiết lập luyện tập',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isBilingual
                                ? 'Chọn khối chủ đề và số lượng câu hỏi phù hợp'
                                : 'Chọn khối chủ đề trong 20 khối và số câu mong muốn',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 1. Chọn số câu hỏi: 10 / 20 / 30 / 50
              Text(
                isBilingual ? 'Số câu hỏi / Number of questions' : 'Số câu hỏi',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: _countOptions.map((count) {
                  final isSelected = _selectedCount == count;
                  return ChoiceChip(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    label: Text(
                      '$count câu',
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF1D4ED8)
                            : const Color(0xFF334155),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFFDBEAFE),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFFCBD5E1),
                      width: isSelected ? 1.5 : 1,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCount = count);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),

              // 2. Chọn khối trong 20 khối kiến thức
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isBilingual
                        ? 'Khối kiến thức / Topic Blocks'
                        : 'Khối kiến thức',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF334155),
                    ),
                  ),
                  if (_selectedBlock != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 36),
                      ),
                      onPressed: () => setState(() => _selectedBlock = null),
                      child: Text(
                        isBilingual ? 'Chọn tất cả / All' : 'Chọn tất cả',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Mục chọn: Tất cả khối
              Material(
                color: _selectedBlock == null
                    ? const Color(0xFFEFF6FF)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: _selectedBlock == null
                        ? const Color(0xFF2563EB)
                        : const Color(0xFFE2E8F0),
                    width: _selectedBlock == null ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selectedBlock = null),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: _selectedBlock == null
                              ? const Color(0xFF2563EB)
                              : const Color(0xFFF1F5F9),
                          foregroundColor: _selectedBlock == null
                              ? Colors.white
                              : const Color(0xFF475569),
                          child: const Icon(
                            Icons.all_inclusive_rounded,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isBilingual
                                    ? 'Tất cả các khối (Toàn bộ 300 câu)'
                                    : 'Tất cả các khối (300 câu)',
                                style: TextStyle(
                                  fontWeight: _selectedBlock == null
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  fontSize: 15,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isBilingual
                                    ? 'Trộn ngẫu nhiên câu hỏi từ toàn bộ 20 khối'
                                    : 'Câu hỏi ngẫu nhiên trong toàn bộ ngân hàng đề',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_selectedBlock == null)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF2563EB),
                            size: 22,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // 20 khối danh sách
              for (final block in PracticeSetupScreen.allBlocks) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Material(
                    color: _selectedBlock == block.number
                        ? const Color(0xFFEFF6FF)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: _selectedBlock == block.number
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFE2E8F0),
                        width: _selectedBlock == block.number ? 2 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () =>
                          setState(() => _selectedBlock = block.number),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: _selectedBlock == block.number
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFFF1F5F9),
                              foregroundColor: _selectedBlock == block.number
                                  ? Colors.white
                                  : const Color(0xFF475569),
                              child: Text(
                                'K${block.number.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    block.title(lang),
                                    style: TextStyle(
                                      fontWeight: _selectedBlock == block.number
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      fontSize: 14.5,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${block.count} câu hỏi',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_selectedBlock == block.number)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF2563EB),
                                size: 22,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // 3. Nút bắt đầu luyện tập (chiều cao >= 48dp)
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PracticeScreen(
                          block: _selectedBlock,
                          count: _selectedCount,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 22),
                  label: Text(
                    isBilingual
                        ? 'Bắt đầu luyện tập / Start Practice'
                        : 'Bắt đầu luyện tập ($_selectedCount câu)',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
