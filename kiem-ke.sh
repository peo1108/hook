#!/system/bin/sh
# Kiểm kê cục bộ, không yêu cầu root.
base=$(CDPATH= cd -P "$(dirname "$0")" && pwd) || exit 1
version=$(printf '%s\n' "${base##*/}" | sed -n 's/^rt \(v[0-9][0-9]*\.[0-9][0-9.]*\)$/\1/p')
cd "$base/driver" || { echo "Thiếu thư mục driver cạnh script." >&2; exit 1; }

inventory() {
    count=0
    for file in ./*.ko; do
        [ -f "$file" ] && [ ! -L "$file" ] || continue
        count=$((count + 1))
        if [ "$1" = hash ]; then
            sha256sum "$file" || return 1
        else
            printf '  %2d  %-22s %s byte\n' "$count" "${file#./}" "$(wc -c < "$file")"
        fi
    done
    [ "$count" -gt 0 ]
}

check() {
    command -v sha256sum >/dev/null 2>&1 || { echo "Thiếu sha256sum."; return 1; }
    hashes=$(inventory hash) || { echo "Không có tệp .ko hoặc lỗi đọc."; return 1; }
    case "$1" in
        hash) printf '%s\n' "$hashes" ;;
        save)
            (set -C; printf '%s\n' "$hashes" > ../SHA256SUMS) &&
                echo "Đã lưu SHA256SUMS." || echo "Không thể ghi hoặc SHA256SUMS đã tồn tại." ;;
        verify)
            [ -f ../SHA256SUMS ] || { echo "Chưa có SHA256SUMS."; return 1; }
            expected=$(cat ../SHA256SUMS) || return 1
            if [ "$hashes" = "$expected" ]; then
                echo "Khớp toàn bộ danh sách và SHA-256."
            else
                echo "Có thay đổi về tên, số lượng hoặc nội dung tệp."
                return 1
            fi ;;
    esac
}

while :; do
    printf '\n====================================\n'
    printf '  KIỂM KÊ MODULE  |  %s\n' "${version:-chưa xác định}"
    printf '====================================\n'
    printf '  1  Danh sách và kích thước\n  2  Xem SHA-256\n  3  Lưu mốc đối chiếu lần đầu\n  4  Kiểm tra thay đổi\n  0  Thoát\n\nChọn [0-4] > '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) inventory list; printf 'Tổng cộng %d tệp .ko\n' "$count" ;;
        2) check hash ;;
        3) check save ;;
        4) check verify ;;
        0) exit 0 ;;
        *) echo "Hãy chọn từ 0 đến 4." ;;
    esac
done
