# TV1.01 — Nền tảng dự án

**Ngày:** Trước handoff TV2 (xem `HANDOFF-2.md`)  
**Người:** Thành viên 1 / nhóm tiền nhiệm  
**Công cụ AI:** Không có log công cụ gốc; tài liệu này tổng hợp từ code và handoff hiện hữu  
**Mục tiêu:** Thiết lập kiến trúc Flutter ba tầng, mô hình câu hỏi/kết quả và kho dữ liệu cục bộ  
**Agent đã làm gì:** Rà soát các thành phần nền tảng hiện hữu để lập hồ sơ bàn giao, không thay đổi lịch sử công việc TV1  
**Áp dụng vào đâu:** `lib/core/`, `lib/data/`, `lib/logic/repositories/`, `assets/data/`  

---

TV1 đặt nền tảng gồm `Result`/`AppError`, model `Question`/`QuizResult`, datasource JSON, repository interface và LocalStore dựa trên SharedPreferences. Ngân hàng 300 câu tại `assets/data/flutter_300_questions.json` là nguồn dữ liệu chuẩn cho các luồng sau này.