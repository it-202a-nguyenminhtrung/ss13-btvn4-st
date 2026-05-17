# Nội dung phần phân tích kỹ thuật bài tập sáng tạo Session 13

# Phân tích kỹ thuật

1. Xác định số lượng Trigger cần tạo
   - Sẽ có 2 Trigger được tạo 1 sự kiện insert và 1 sự kiện update
2. Sự kiện kích hoạt (INSERT/UPDATE) và thời điểm (BEFORE/AFTER)
   - Sự kiện INSERT sẽ được diễn ra vào thời điểm BEFORE để check trùng
   - Sự kiện UPDATE sẽ được diễn ra vào thời điểm BEFORE để check trạng thái trước khi cập nhật
3. Trình bày mệnh đề truy vấn (WHERE) để giải quyết 2 ngoại lệ trên
   - Với ngoại lệ 1: Mệnh đề truy vấn WHERE sẽ hoạt động bằng cách sử dụng điều kiện WHERE status = 'Cancelled'
   - Với ngoại lệ 2: Mệnh đề truy vấn WHERE sẽ hoạt động bằng cách sử dụng điều kiện WHERE appointment_id <> OLD.appointment_id;
