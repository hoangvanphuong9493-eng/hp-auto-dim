# Lịch sử làm việc: HP Auto Dim 2.16.0 → 2.17.1

Ghi lại các vấn đề người dùng gặp, nguyên nhân tìm được, cách đã sửa và cách đã kiểm tra, để phiên làm việc sau có thể làm tiếp.

## Cách đã kiểm tra

Không có SketchUp thật trong môi trường làm việc. Mọi thay đổi được kiểm tra bằng một bộ giả lập SketchUp Ruby API chạy trên Ruby 3.2 và 3.3. Từ 2.17.0 bộ giả lập và các ca kiểm tra nằm trong `test/` (`ruby test/run_all.rb`); trước đó bộ giả lập chỉ nằm trên máy làm việc và đã mất:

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

### 8. Giao diện mới, vẫn còn bug file và dim lỗi khi thay đổi đối tượng (2.17.0)
Người dùng yêu cầu bỏ 2 nút "Hiển thị kích thước khi chọn" và "Xóa kích thước (scene hiện tại)", làm lại giao diện và bảng Cài đặt; vẫn gặp bug file và dim lỗi khi thay đổi đối tượng.
- Bỏ hẳn tính năng hiển thị kích thước khi chọn (cả lớp `Sketchup::Overlay`) và lệnh xóa dim của scene hiện tại; "Xóa TẤT CẢ" vào menu con Quản lý và hỏi lại.
- Bảng Cài đặt là `UI::HtmlDialog` (`ui/settings.html`), kiểm tra giá trị cả ở giao diện lẫn Ruby (`validate_settings`); mặc định trong `SETTINGS_DEFAULTS`.
- **Bug file:** bản cũ chỉ chặn theo tên công cụ, vẫn có thể tự sửa model khi một thao tác khác đang mở dở (plugin khác, hoặc công cụ native giữa hai click). Giờ theo dõi `onTransactionStart/Commit/Abort/Empty` (`op_open`) và trạng thái công cụ qua `ToolsObserver` (`tool_state`); chỉ sửa khi không có thao tác mở, không mở group, công cụ ở trạng thái nghỉ, không phải công cụ Ruby (`safe_to_update?`). Nhờ vậy dim cập nhật ngay sau khi Move xong mà không cần về công cụ Chọn.
- Không chuyển tag vào thư mục và không ghi thuộc tính lên `LayerFolder` trong lúc tự cập nhật; không để lại nhóm dim rỗng (`drop_if_empty`).
- **Dim lỗi khi thay đổi đối tượng:** bản 2.16.6–2.16.7 vẽ lại vào nhóm dim cũ kể cả khi nhóm đã bị dời (người dùng dời cả tủ lẫn dim) nên dim lệch gấp đôi. Giờ chỉ dùng lại nhóm khi `transformation.identity?` (`reusable_group?`).
- Nhóm gốc bị xóa nhưng còn bản copy: bộ dim coi như đã xóa (`owned_items`).
- Dấu vân tay của đối tượng được dim gồm cả hộp bao, để bắt thay đổi mà observer không báo.
- Nút "Cập nhật kích thước" (`manual_refresh`) báo người dùng hoàn tất thao tác / thoát group trước nếu chưa an toàn.

### 9. Dim nhảy về gốc toạ độ (2.17.1)
Phân tích file "C DƯƠNG P NGỦ" (SketchUp 2023, 9 bộ Dim liên tiếp, 3 phòng đặt xa gốc toạ độ). Dim trong file có đoạn "~ 18602", "~ 21497" mm. Giải toạ độ dim: các điểm neo vào tủ/giường bị lệch đúng (21085, 5364) = góc trong của phòng; điểm neo vào tường đúng. Nguyên nhân: lúc tạo dim các tủ nằm ngoài cùng; sau đó tủ được gom vào group mới gốc tại góc phòng, persistent id giữ nguyên nhưng `transformation` thành toạ độ trong group mới. Code chỉ nhân các transform trên đường dẫn đã lưu (`inst_product(path)`) nên thiếu transform của group mới.
- `owner_world_tr` / `world_tr_of`: lần ngược từ nơi chứa (Model hoặc definition) lên mọi cấp cha hiện tại; component nhiều bản thì chọn bản có trong đường dẫn đã lưu, nếu không thì bản đặt điểm gần vị trí lúc tạo nhất.
- `resolve_bound`, `resolve_anchor_exact`, `resolve_by_trk` (hộp bao thế giới `world_bounds`), `depth_range` dùng cách tính trên.
- Kích thước đối tượng / cánh: `ctx_transforms` + `pre_tr` đưa đối tượng đã bị lồng sâu hơn về toạ độ của ngữ cảnh lúc tạo dim.
- Dấu vân tay của đối tượng được dim gồm cả biến đổi của các cấp cha, để chỉ dời group cha cũng cập nhật dim.
- Ca kiểm tra `test/cases/nest_test.rb` mô phỏng đúng tình huống; bản 2.17.0 cho dim tại 915 / 2415 mm (lệch 21085), bản 2.17.1 đúng chỗ.

## Hạn chế đã biết

- Dim không cập nhật khi đang kéo dở (Move, Push/Pull…), đang mở group, hoặc đang dùng công cụ của plugin (kể cả công cụ dim của HP Auto Dim); cập nhật khoảng 1–3 giây sau khi xong.
- Sau Undo, dim không tự cập nhật cho đến lần sửa tiếp theo.
- Dim cắt chế độ "từ đáy đối tượng" + "chỉ tính chi tiết nhìn thấy": vật che khuất đặt xa đường cắt không tự kích hoạt cập nhật; bấm "Cập nhật kích thước".
- Điểm neo không gắn chi tiết nào (chỉ có hộp bao) không tự về vị trí cũ nếu đã bị nhảy trước khi cài 2.16.7.

## Gợi ý cho lần sau

- Nghiệm thu trên SketchUp thật (người dùng đang dùng SketchUp 2023.0.419; nên cập nhật bản vá 2023 mới nhất).
- Nếu vẫn còn bug file: cần biết hiện tượng cụ thể (cửa sổ BugSplat, thông báo khi mở/lưu file, kết quả Fix Problems) và nội dung Ruby Console.
