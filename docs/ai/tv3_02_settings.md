# TV3.02 — Cài đặt và dữ liệu cục bộ

**Ngày:** 22/11/2026  
**Người:** Thành viên 3 / AI Agent  
**Công cụ AI:** AI Agent  
**Mục tiêu:** Hoàn thiện cài đặt, mặc định Thi thử và quản lý dữ liệu cục bộ  
**Agent đã làm gì:** Thêm SettingsProvider, màn Cài đặt, key dữ liệu mới và test reset  
**Áp dụng vào đâu:** `SettingsScreen`, `SettingsProvider`, `LocalStore`, `ExamScreen`  

---

## Phạm vi

- `SettingsScreen` có ba nhóm: ngôn ngữ, mặc định Thi thử và dữ liệu của tôi.
- `SettingsProvider` điều phối đọc, lưu số câu/phút mặc định, đếm dữ liệu và các thao tác xóa.
- Ngôn ngữ vẫn do `LanguageProvider` quản lý nên giao diện đổi ngay, đồng thời được ghi vào `settings`.

## Lưu trữ

- `SharedPreferences` dùng ba key thật: `history_list`, `wrong_question_codes`, `settings`.
- `history_list` chứa JSON các `QuizResult`; `wrong_question_codes` là `StringList` số câu sai; `settings` là JSON ngôn ngữ và mặc định Thi thử.
- Có đọc fallback key cũ để người dùng nâng cấp không mất dữ liệu. Ngân hàng đề là asset chỉ đọc: `assets/data/flutter_300_questions.json`.

## An toàn và UX

- Xóa lịch sử, xóa câu sai và reset đều qua `AlertDialog`: tránh chạm nhầm và mất tiến độ không thể khôi phục.
- Loading/Error dùng state views; UI dùng `LayoutBuilder` + `ListView`, không cố định chiều cao và nút xóa cao 48dp.
- Thi thử đọc `settings` khi mở màn để lấy số câu/phút mặc định hiện tại.

## AI và kiểm thử

- Công cụ ghi nhận trong UI là AI Agent; các tài liệu luồng trước nằm trong `docs/ai/`.
- `tv3_03_settings_provider_test.dart` kiểm tra lưu mặc định Thi thử và reset lịch sử/câu sai/cài đặt.
- `tv3_05_settings_test.dart` kiểm tra màn Cài đặt hiển thị đủ 3 lựa chọn ngôn ngữ và không che hiệu ứng ink splash.