#!/system/bin/sh
# Chỉ yêu cầu root cho lệnh insmod.
base=$(CDPATH='' cd -P "$(dirname "$0")" && pwd) || exit 1
version=$(printf '%s\n' "${base##*/}" | sed -n 's/^rt \(v[0-9][0-9]*\.[0-9][0-9]*\(\.[0-9][0-9]*\)*\)$/\1/p')
dir=$base/driver
if [ ! -d "$dir" ] || [ -L "$dir" ] || [ ! -r "$dir" ]; then
    echo 'Không truy cập được thư mục driver cạnh flash.sh.' >&2
    exit 1
fi
uid=$(id -u) || exit 1
access='su khi nạp'
[ "$uid" != 0 ] || access=root

insert_module() {
    if [ ! -f "$1" ] || [ -L "$1" ]; then
        echo 'Tệp đã thay đổi hoặc không còn tồn tại.'
        return 1
    fi
    if [ "$uid" = 0 ]; then
        /system/bin/insmod "$1"
    else
        case "$1" in
            *"'"*) echo 'Đường dẫn chứa dấu nháy đơn. Hãy đổi tên.'; return 1 ;;
        esac
        su -c "/system/bin/insmod '$1'"
    fi
}

while :; do
    set --
    for file in "$dir"/*.ko; do
        [ -f "$file" ] && [ ! -L "$file" ] || continue
        case "${file##*/}" in
            *[!a-zA-Z0-9._+@\ -]*) echo 'Bỏ qua tên tệp có ký tự đặc biệt.'; continue ;;
        esac
        set -- "$@" "$file"
    done
    printf '\n===== RT %s | NẠP MODULE =====\n' "${version:-chưa rõ phiên bản}"
    printf 'Kernel  %s  •  %s  •  %s\n' "$(uname -r)" "$(uname -m)" "$access"
    [ "$#" -gt 0 ] || { echo 'Không tìm thấy tệp .ko hợp lệ trong driver/.'; exit 1; }
    i=0
    for file do
        i=$((i+1))
        printf '  %2d  %s\n' "$i" "${file##*/}"
    done
    printf '   A  Nạp tất cả theo thứ tự trên\n   L  Xem module đang nạp\n   0  Thoát\nChọn số hoặc chữ > '
    IFS= read -r choice || exit 0
    case "$choice" in
        0) exit 0 ;;
        l|L) cut -d ' ' -f 1 /proc/modules || echo 'Không đọc được /proc/modules.'; continue ;;
        a|A) ;;
        ''|0*|*[!0-9]*) echo 'Lựa chọn không hợp lệ.'; continue ;;
        *)
            if ! [ "$choice" -ge 1 ] 2>/dev/null || ! [ "$choice" -le "$#" ] 2>/dev/null; then
                echo 'Số ngoài danh sách.'
                continue
            fi
            while [ "$choice" -gt 1 ]; do shift; choice=$((choice-1)); done
            set -- "$1" ;;
    esac
    printf '\nSắp nạp %s module bằng root\n' "$#"
    printf '  %s\n' "$@"
    printf 'Sai kernel có thể làm máy treo hoặc khởi động lại.\nGõ NAP để xác nhận, Enter để hủy > '
    IFS= read -r confirm || exit 0
    [ "$confirm" = NAP ] || { echo 'Đã hủy.'; continue; }
    ok=0
    for file do
        if insert_module "$file"; then
            printf '[OK] %s\n' "${file##*/}"
            ok=$((ok+1))
        else
            printf '[LỖI %s] %s • Dừng tại đây.\n' "$?" "${file##*/}"
            break
        fi
    done
    printf 'Đã nạp %s/%s. Khởi động lại để kết thúc phiên.\n' "$ok" "$#"
done
