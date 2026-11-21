# TV3.03 — Chốt kiểm thử và trợ năng

**Ngày:** 22/11/2026  
**Người:** Thành viên 3 / AI Agent  
**Công cụ AI:** AI Agent  
**Mục tiêu:** Chốt suite kiểm thử và bổ sung kiểm tra trợ năng  
**Agent đã làm gì:** Đếm baseline, tạo test `meetsGuideline`, chạy analyzer/test và lập báo cáo  
**Áp dụng vào đâu:** `test/widget/tv3_04_accessibility_test.dart`, `docs/test_results.md`  

---

## Baseline

- Trước khi thêm test trợ năng, workspace có 22 file test và 77 test khai báo; suite đã xanh.
- Các yêu cầu nghiệp vụ quan trọng đã có coverage: thống kê 20 khối, reset/xóa dữ liệu, đổi ngôn ngữ giữa bài, lọc theo khối và lưu/đọc lịch sử.

## Test mới

- `test/widget/tv3_04_accessibility_test.dart` có đúng 2 widget test.
- HomeScreen và PracticeScreen được bọc bằng `MaterialApp(theme: AppTheme.light)` cùng `LanguageProvider`/`AppStringsScope` thật.
- Mỗi test kiểm tra semantics cụ thể, sau đó chạy `labeledTapTargetGuideline`, `androidTapTargetGuideline` và `textContrastGuideline`.

## Giá trị trợ năng

- `labeledTapTargetGuideline` phát hiện control tương tác không có nhãn cho TalkBack/VoiceOver.
- `androidTapTargetGuideline` kiểm tra vùng chạm Material tối thiểu 48dp trên Android.
- `textContrastGuideline` bảo vệ khả năng đọc chữ với người thị lực kém; đây là tín hiệu chất lượng UX ngoài kiểm thử luồng nghiệp vụ.