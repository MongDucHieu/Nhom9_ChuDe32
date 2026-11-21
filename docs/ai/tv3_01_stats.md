# TV3.01 — Thống kê theo 20 khối

**Ngày:** 22/11/2026  
**Người:** Thành viên 3 / AI Agent  
**Công cụ AI:** AI Agent  
**Mục tiêu:** Hoàn thiện thống kê theo 20 khối từ lịch sử học tập  
**Agent đã làm gì:** Thêm service/provider/UI thống kê, test range và trạng thái lỗi/rỗng  
**Áp dụng vào đâu:** `StatsService`, `StatsProvider`, `StatsScreen`, test TV3  

---

## Phạm vi

- Hoàn thiện `StatsService`, thêm `StatsProvider` và `StatsScreen`.
- Không sửa `lib/core/`, model `QuizResult`, các provider TV2 hoặc test cũ theo `HANDOFF-2.md`.
- Màn hình có đủ Loading, Empty, Error; mọi nút hành động dùng kích thước tối thiểu 48dp từ theme/state view.

## Dữ liệu và công thức

- Tổng số bài là số phần tử lịch sử; tổng câu đã làm là tổng `QuizResult.total`.
- Điểm trung bình là trung bình cộng `score10` từng bài, trong đó `score10 = correct * 10 / total`.
- Với từng câu trong `questionNumbers`, tra khối theo `blocks[].question_range` của JSON (hai đầu mút đều được tính). Câu thuộc `wrongNumbers` là sai, các câu còn lại là đúng.
- `% đúng khối = số câu đúng của khối / số câu đã làm thuộc khối * 100`. Khối chưa làm hiển thị `—`, thanh 0% màu đỏ nhưng không được chọn làm gợi ý ôn.
- Gợi ý ôn là khối đã có dữ liệu có accuracy thấp nhất; nếu hòa, lấy khối xuất hiện trước theo thứ tự JSON.

## UI

- `LayoutBuilder` chỉ giới hạn chiều rộng 720dp trên màn lớn; nội dung luôn ở `ListView`, không đặt chiều cao cứng.
- 20 khối được hiển thị riêng từng dòng: tên, `LinearProgressIndicator`, số đúng/tổng và phần trăm; đỏ `<50%`, vàng `<80%`, xanh `>=80%`.
- Empty dẫn đến `PracticeSetupScreen`; Error có nút xóa lịch sử lỗi qua `HistoryRepository.clear()`.

## Kiểm thử

- `tv3_01_stats_service_test.dart`: biên range 20/21, 143/162, 265 và gợi ý khối yếu.
- `tv3_02_stats_provider_test.dart`: Empty và Error → xóa dữ liệu hỏng → Empty.