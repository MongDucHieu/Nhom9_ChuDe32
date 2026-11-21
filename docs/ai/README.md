# `docs/ai/` — Quy ước lưu log hội thoại AI

Thư mục này lưu lại **log hội thoại AI** của cả 3 thành viên, phục vụ hai mục tiêu:

1. **Đối chiếu khi vấn đáp.** Khi thầy hỏi "AI hỗ trợ phần nào?", sinh viên chỉ vào
   đúng file log tương ứng và kể lại đã hiểu / sửa gì — có bằng chứng trong repo.
2. **Chứng minh quy trình.** Mỗi file log ứng với đúng một Prompt trong file kế hoạch,
   nên đối chiếu được "đầu việc nào đã làm, ai làm, làm ngày nào".

---

## Quy ước đặt tên file

```
tv<N>_<SS>_<tên-ngắn>.md
 │   │     └── tên ngắn gợi nhớ nội dung (chữ thường, gạch dưới)
 │   └── số thứ tự trong nhóm Prompt của thành viên đó (01, 02, 03...)
 └── mã thành viên: tv1 = Thành viên 1, tv2 = Thành viên 2, tv3 = Thành viên 3
```

Danh sách file dự kiến theo kế hoạch:

| Thành viên | File log tương ứng Prompt |
| --- | --- |
| **TV1** | `tv1_01_khung.md` · `tv1_02_i18n.md` · `tv1_03_data.md` · `tv1_04_store.md` · `tv1_05_test.md` |
| **TV2** | `tv2_01_home.md` · `tv2_02_practice.md` · `tv2_03_exam.md` · `tv2_04_wrong.md` · `tv2_05_test.md` |
| **TV3** | `tv3_01_stats.md` · `tv3_02_settings.md` · `tv3_03_tests.md` · `tv3_04_ci.md` · `tv3_05_release.md` · `tv3_06_docs.md` |

> Tên file là **quy ước bắt buộc** — người sau chỉ thêm file mới theo đúng mẫu trên,
> không đổi tên file của người trước.

---

## Format chuẩn của mỗi file log

Mọi file log đều mở đầu bằng **bảng 5 dòng** (định dạng thống nhất):

```markdown
| Mục | Nội dung |
| --- | --- |
| **Ngày** | dd/mm/yyyy |
| **Người** | Tên thành viên |
| **Công cụ AI** | Tên công cụ + phiên bản mô hình |
| **Mục tiêu** | Một câu tóm tắt Prompt này làm gì |
```

Sau đó có 4 mục bắt buộc:

1. **Prompt đã gửi** — trích nguyên văn (hoặc rút gọn có ghi chú) nội dung Prompt.
2. **Agent đã làm gì** — liệt kê các bước cụ thể, nêu rõ đã **bắt được và sửa lỗi gì**.
3. **Áp dụng vào đâu** — bảng: `File | Vai trò` (mọi file đã tạo/sửa trong Prompt này).
4. **Các điểm thầy có thể hỏi vấn đáp** — 2–4 câu hỏi kèm câu trả lời mẫu.

Với Prompt kiểm thử, thêm mục **"Kết quả kiểm chứng"** (kết quả `flutter analyze`
và `flutter test`) và mục **"Câu lệnh Git in sẵn"** (các lệnh `git add` / `git commit` mà
sinh viên tự chạy — **AI không bao giờ tự chạy `git add/commit/push`**).

---

## Quy tắc bắt buộc khi làm việc với AI

| Quy tắc | Lý do |
| --- | --- |
| AI **không** chạy `git add` / `git commit` / `git push` | Lịch sử commit phải do sinh viên tự chạy để đúng tay từng người |
| AI **không** tự bịa kết quả chạy thử | Phải trung thực: chỉ ghi kết quả đã thực sự chạy |
| AI viết code **hoàn chỉnh**, không để `// TODO` trong phạm vi của mình | Nộp bài không có code viết dở |
| AI sửa **lỗi logic, lỗi cấu trúc, lỗi đặt tên** theo đúng thiết kế trong kế hoạch | Giữ đúng kiến trúc đã thống nhất |
| AI **không tự thêm tính năng** ngoài phạm vi được giao | Tránh lấn phần việc của thành viên khác và tránh mất điểm ổn định |
| Sau **mỗi Prompt**, cập nhật file log tương ứng trong thư mục này | Đủ bằng chứng cho vấn đáp |

---

## Khi bàn giao giữa các giai đoạn

Mỗi lần bàn giao phải có **file HANDOFF ở gốc repo**:

| File | Ai viết | Nội dung |
| --- | --- | --- |
| `HANDOFF-1.md` | TV1 → TV2 | 5 mục: cách chạy 15 phút · đã xong gì ở file nào · TV2 làm tiếp gì · file nào KHÔNG được đổi tên · vướng mắc còn lại |
| `HANDOFF-2.md` | TV2 → TV3 | 5 mục như trên + cấu hình thi thử mặc định + danh sách file TV3 ĐƯỢC thêm / KHÔNG được sửa |

TV3 sẽ tổng hợp thêm `docs/ai/README.md` này thành bản cuối cùng cho toàn nhóm.
