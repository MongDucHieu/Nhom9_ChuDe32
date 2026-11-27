# TV3.04 — CI và quét bảo mật

**Ngày:** 22/11/2026  
**Người:** Thành viên 3 / AI Agent  
**Công cụ AI:** AI Agent  
**Mục tiêu:** Thiết lập CI và kiểm tra không lộ bí mật  
**Agent đã làm gì:** Tạo GitHub Actions, cập nhật ignore và quét source/lịch sử Git  
**Áp dụng vào đâu:** `.github/workflows/ci.yml`, `.gitignore`, tài liệu bảo mật  

---

## CI

- Tạo `.github/workflows/ci.yml` chạy trên `ubuntu-latest` khi có mọi `push` và `pull_request`.
- Workflow dùng `subosito/flutter-action@v2` với Flutter `stable`, sau đó chạy lần lượt `flutter pub get`, `flutter analyze`, `flutter test`.
- File workflow cũ `ci.yaml` được thay thế để không chạy trùng hai pipeline cùng một commit.

## .gitignore

- Bổ sung loại trừ cho `.dart_tool/`, `build/`, `.idea/`, `*.iml`, `.env`, `android/key.properties`, `*.jks`, `*.keystore`, và `docs/ai/*.tmp`.
- Khóa ký Android và file cấu hình môi trường phải ở máy/secret store riêng, không được commit vào Git.

## Kết quả quét bảo mật

- Đã quét working tree đã theo dõi và toàn bộ `git log -p --all` theo các từ khóa: `api_key`, `secret`, `password`, `token`, `bearer`, `AIza`, `sk-`.
- Không tìm thấy credential hoạt động trong source/configuration/workflow. Các kết quả khớp nằm trong `assets/data/flutter_300_questions.json` và patch lịch sử tương ứng: đây là nội dung câu hỏi/đáp án minh họa về bảo mật, gồm placeholder như `$token`, `AIzaSy...`, `sk_live_...`; không phải khóa thật của dự án. Một kết quả ngoài asset là thuộc tính menu macOS trong `macos/Runner/Base.lproj/MainMenu.xib`, không chứa credential.
- Không xóa các ví dụ học thuật này vì sẽ làm sai nội dung ngân hàng 300 câu; không có bí mật thực tế cần thu hồi hoặc thay thế.

## Đoạn README cho Prompt 3.6

```md
## Bảo mật

- Không commit API key, token, mật khẩu, keystore hoặc `android/key.properties`.
- Dùng `.env`/secret store của CI cho cấu hình nhạy cảm; khóa thật chỉ dùng ở backend, không nhúng trong app Flutter.
- CI chạy `flutter analyze` và `flutter test` trên mọi push/pull request để chặn lỗi trước khi hợp nhất mã.
```