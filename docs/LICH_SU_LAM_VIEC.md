# Lịch sử làm việc: HP Auto Dim 2.16.0 → 2.16.7

Ghi lại các vấn đề người dùng gặp, nguyên nhân tìm được, cách đã sửa và cách đã kiểm tra, để phiên làm việc sau có thể làm tiếp.

## Cách đã kiểm tra

Không có SketchUp thật trong môi trường làm việc. Mọi thay đổi được kiểm tra bằng một bộ giả lập SketchUp Ruby API (viết riêng, không nằm trong repo) chạy trên Ruby 3.2 và 3.3:

- So sánh bản gốc 2.16.0 với bản mới: kích thước dim tạo ra phải giống hệt.
- Kịch bản cho từng lỗi: dim cắt ở scene Front, xóa dim rồi đổi kích thước, Undo, đang dùng Move, đang mở group, copy nhóm dim, thư mục tag, group lớn to ra…
- Chạy thêm ở chế độ `frozen_string_literal` để đón trước Ruby mới hơn.

**Chưa nghiệm thu trên SketchUp thật.** Khi có lỗi, xem **Window > Ruby Console**.

## Kiểm tra an toàn ban đầu

Plugin không chạy lệnh hệ thống, không truy cập mạng, không đọc/ghi registry hay file ngoài icon của nó. Cài đặt lưu bằng `Sketchup.write_default`.

## Các vấn đề và cách sửa

### 1. Giật/đơ màn hình (2.16.1)
- `find_entity_by_persistent_id` được gọi lặp cho từng pid mỗi 3 giây và mỗi lượt cập nhật. Đã gom tra cứu một lượt và nhớ lại (`entities_by_pid` trong `tracking.rb`).
- Mỗi chỉnh sửa ở bất kỳ đâu làm tính lại mọi Dim cắt của scene. Giờ chỉ tính lại bộ dim có đối tượng nằm gần đường đo bị thay đổi (`region_fp`, `remember_region`).
- Dấu vân tay definition dựa trên bộ đếm thay đổi của observer thay vì đọc lại mọi đỉnh.
- Cài đặt được giữ trong bộ nhớ (`pref` / `set_pref`).
- Debounce thật: chạy 1 giây sau thao tác cuối, tối đa 4 giây.

### 2. Xóa dim rồi đổi kích thước thì dim bị tạo lại (2.16.2)
Bộ dim tạo từ bản cũ không lưu `ndim`, nên `dim_set_state` luôn coi là còn nguyên. Giờ không còn dim nào của bộ thì coi như đã xóa.

### 3. Khựng khi xoay (Orbit) (2.16.3)
- Không poll/cập nhật khi camera đang chuyển động (`camera_moving?`).
- Overlay "kích thước khi chọn" chỉ đăng ký khi bật tính năng.
- Không gắn observer lên mọi definition.
- Lệnh **Kiểm tra hiệu năng (lag)** (`diagnose`).

### 4. Gọn bảng Tags (2.16.4)
Tag DIM nằm trong thư mục tag `HP DIM` (`dim_folder`, `file_tag`, `organize_tags`). Tag người dùng tự chuyển sang thư mục khác được giữ nguyên.

### 5. Dim cắt ở scene Front, dim vào trong đối tượng (2.16.5)
- Tìm thêm 0.5mm ở hai đầu đường cắt (`cut_hits` với `ext`).
- Hút điểm cuối vào mặt gần nhất nếu click hụt khoảng 12 pixel.
- Cắt giữa chiều sâu khi nhìn thẳng (`aligned_view_dir`, `depth_range`, `depth_choice`).
- Cài đặt "Kích thước đối tượng: vị trí dim" (Ngoài/Trong) và "offset vào trong" (`inside_specs`).
- Nhóm dim bản copy không bị xóa: lưu `gpid` của nhóm gốc (`owned_items`).

### 6. Plugin dễ làm hỏng file; Dim cắt mặt trước cánh vẫn lỗi (2.16.6)
- Chỉ tự cập nhật khi đang ở công cụ Chọn (hoặc camera) và không mở group (`safe_to_update?`).
- Không chèn thao tác sau Undo/Redo (`after_undo`), chờ lần sửa tiếp theo.
- Vẽ lại trong chính nhóm dim cũ (`redraw_in_group`), không sinh definition rác.
- Dim cắt mặc định cắt mặt trước, lùi 0.5–2mm vào vật liệu (`tool_cut`, `FRONT_OFFSETS`). **Ctrl** đổi sang cắt giữa chiều sâu.
- Section Plane không cắt qua tủ: tự cắt theo điểm đã click.

### 7. Dim nhảy lung tung (2.16.7)
Phân tích file người dùng ("A TUYẾN P NGỦ", SketchUp 2023, 55 bộ dim): 67/140 điểm neo không bám đỉnh/cạnh và được tính theo **tỉ lệ % hộp bao của group ngoài cùng** (group "CT 2" ~2.3×3×2.4m). Sửa bất kỳ thứ gì làm hộp bao đổi thì dim trượt theo.
- `resolve_anchor`: ưu tiên vị trí trong chi tiết (theo đường dẫn group) trước hộp bao ngoài cùng.
- `resolve_by_trk`: giữ khoảng cách cố định (mm) tới mép gần nhất của hộp bao thay vì tỉ lệ %.

File đó còn dữ liệu của plugin HP khác (`HPScene4`, `HP_LayoutV4`). Nếu HPScene4 xoay/dời đối tượng khi tạo scene, dim cũng sẽ cập nhật theo vị trí mới.

## Hạn chế đã biết

- Dim không cập nhật ngay khi đang ở công cụ Move hay đang mở group; cập nhật khoảng 1–3 giây sau khi về công cụ Chọn hoặc thoát group.
- Sau Undo, dim không tự cập nhật cho đến lần sửa tiếp theo.
- Dim cắt chế độ "từ đáy đối tượng" + "chỉ tính chi tiết nhìn thấy": vật che khuất đặt xa đường cắt không tự kích hoạt cập nhật; bấm "Cập nhật kích thước".
- Điểm neo không gắn chi tiết nào (chỉ có hộp bao) không tự về vị trí cũ nếu đã bị nhảy trước khi cài 2.16.7.

## Gợi ý cho lần sau

- Đưa bộ giả lập SketchUp API vào repo (`test/`) để chạy lại các kịch bản.
- Nghiệm thu trên SketchUp 2026 với model thật.
