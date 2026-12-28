# RT cho Android

[Tải bản mới nhất](https://github.com/peo1108/hook/releases/latest) · Chọn tệp `rt-v…zip` trong **Assets**. Gói mã nguồn của GitHub chỉ chứa công cụ.

Giải nén, mở terminal trong thư mục `rt v1.3` hoặc phiên bản tương ứng rồi chạy `sh flash.sh`. Giữ `flash.sh` cạnh thư mục `driver`. Dùng thư mục riêng mà bạn tin cậy và root có thể đọc.

- Chọn số để nạp một tệp `.ko` ở ngay trong `driver/`. Tên được hỗ trợ gồm chữ và số ASCII, khoảng trắng và các ký tự `._+@-`.
- Chọn **A** để nạp theo thứ tự hiển thị. Nếu module có phụ thuộc, hãy chọn từng số theo thứ tự phù hợp. Khi có lỗi, các module đã nạp thành công vẫn hoạt động.
- Gõ **NAP** để xác nhận và cấp quyền root nếu được hỏi. Nhấn Enter để hủy. Chọn **L** để xem danh sách đang nạp hoặc **0** để thoát.

Chỉ nạp module tin cậy và phù hợp với kernel hiện tại. Menu hiển thị kernel và kiến trúc để bạn đối chiếu. Script không kiểm tra tương thích, không ghi phân vùng và không cài tự khởi động. Module không tương thích có thể khiến máy treo hoặc khởi động lại.

## Phát hành phiên bản mới

Tên thư mục quyết định nhãn menu, tên ZIP và tag. Ví dụ, đặt bộ tệp mới trong `rt v1.4/driver`. Từ thư mục cha của `hook`, dùng Python 3.12 trở lên và GitHub CLI đã đăng nhập.

```powershell
python hook/package_rt.py "rt v1.4" --publish
```

Lệnh này đóng gói **toàn bộ** thư mục driver cùng flash.sh từ hook và công khai trên peo1108/hook. Hãy đẩy commit chứa shell lên GitHub trước khi phát hành. Bỏ `--publish` để chỉ tạo ZIP cục bộ. Công cụ không ghi đè ZIP đã có.

## Kiểm kê module trên Android

Đặt `kiem-ke.sh` cạnh thư mục `driver` trong `rt v1.3`. Mở terminal trong thư mục `rt v1.3` và chạy `sh kiem-ke.sh`. Không cần root.

Menu lấy phiên bản từ tên thư mục chứa script. Khi chuyển sang `rt v1.4`, đặt script và thư mục driver mới ở đó. Phiên bản hiển thị là nhãn thư mục, không xác thực phiên bản bên trong tệp.

- Chọn 1 để xem tên và dung lượng, 2 để xem SHA-256.
- Chọn 3 để lưu SHA256SUMS khi đã tin cậy bộ tệp ban đầu. Script không ghi đè mốc đã có.
- Chọn 4 để so sánh với mốc của cùng phiên bản. Giữ bản sao mốc ở nơi tin cậy.

Công cụ chỉ kiểm kê tệp cục bộ. Không tải hay nạp module.
