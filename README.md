# Kiểm kê module trên Android

Đặt `kiem-ke.sh` cạnh thư mục `driver` trong `rt v1.3`. Mở terminal trong thư mục `rt v1.3` và chạy `sh kiem-ke.sh`. Không cần root.

Menu lấy phiên bản từ tên thư mục chứa script. Khi chuyển sang `rt v1.4`, đặt script và thư mục driver mới ở đó. Phiên bản hiển thị là nhãn thư mục, không xác thực phiên bản bên trong tệp.

- Chọn 1 để xem tên và dung lượng, 2 để xem SHA-256.
- Chọn 3 để lưu SHA256SUMS khi đã tin cậy bộ tệp ban đầu. Script không ghi đè mốc đã có.
- Chọn 4 để so sánh với mốc của cùng phiên bản. Giữ bản sao mốc ở nơi tin cậy.

Công cụ chỉ kiểm kê tệp cục bộ. Không tải hay nạp module.