/*
BÀI 4: VẤN ĐỀ KIỂU DỮ LIỆU SDT (TỪ INT THÀNH VARCHAR)
Hiện trạng & Nỗi đau: Kiểu Integer tự nuốt trọn mọi số '0' ở đầu dãy số điện thoại (ví dụ: '098' -> 98). Đổi trực tiếp trên Data rất lớn.

Phân tích 2 Giải pháp (Chống Sập):
- Phương án 1: Trực tiếp thay đổi kiểu trên bảng với lệnh (DDL ngầm khóa / In-place Alter). 
   >> Lợi & Hại: Đơn giản gõ 1 phát là xong. TUY NHIÊN, với bộ cơ sở dữ liệu cũ, đổi data Type cần Engine chạy đè lại 2 Triệu dòng. Khoảng nghỉ này DB sẽ Lock dính chặt cái CSDL lại. App gửi yêu cầu lấy số hay Update vào sẽ bị Blocked -> Sập Trang Hàng Loạt.
- Phương án 2: Shadow Migration Pattern (Copy số lượng nhỏ Zero-Downtime). 
   >> Lợi & Hại: An toàn 100% không làm nghẽn cổ chai App, ko sập. Mất tài nguyên lưu đôi cột và phức tạp khâu tổ chức mã để Dev ghép code.

SO SÁNH & CHỐT LỰA CHỌN GÂY ÍT SAT THƯƠNG NHẤT:
Với bộ DBMS Database tối tân hiện tại (VD như hệ MySQL 8.x, v.v..), chúng ta có thể kết hợp Phương Án 1 + Option Inplace nâng cao để tắt tính năng Khóa Ngầm.

* LỆNH DDL CHUYỂN ĐỔI DUY NHẤT LỰA CHỌN TỐT NHẤT: *
*/

ALTER TABLE USERS 
MODIFY COLUMN Phone VARCHAR(15), 
ALGORITHM=INPLACE,  -- Cho thuật toán ngầm đổi data ko load copy bảng
LOCK=NONE;          -- Báo DataEngine không cấm các lệnh update/select mới truy cập hệ thống Live

-- Note DML Dev thêm thao tác đệm logic (Cập nhật trả lại số không):
-- UPDATE USERS SET Phone = CONCAT('0', Phone) WHERE LENGTH(Phone) <= 9;
