# HP Auto Dim

Plugin SketchUp tạo kích thước (DIM) tự động cho đồ nội thất: Dim liên tiếp, Dim cắt, kích thước đối tượng, kích thước cánh + tim lỗ, đo nhanh. Kích thước nằm trong thư mục tag **HP DIM**, mỗi scene một tag riêng, và tự cập nhật khi đối tượng thay đổi.

- Phiên bản hiện tại: **2.17.1**
- Yêu cầu: SketchUp 2020 trở lên (Windows/macOS). Thư mục tag cần SketchUp 2021+.

## Cài đặt

1. Tải file [`dist/HP_AutoDim_v2.17.1.rbz`](dist/HP_AutoDim_v2.17.1.rbz). Các bản trước vẫn nằm trong `dist/` nếu cần quay lại.
2. Trong SketchUp: **Extension Manager > Install Extension**, chọn file `.rbz`.
3. **Khởi động lại SketchUp.**

Plugin chưa được ký số. Nếu SketchUp không nạp plugin, vào **Extension Manager > biểu tượng bánh răng > Loading Policy**, chọn **Approve Unidentified Extensions**, rồi khởi động lại SketchUp.

## Cấu trúc repo

| Đường dẫn | Nội dung |
|---|---|
| `src/hp_auto_dim.rb` | File đăng ký extension |
| `src/hp_auto_dim/main.rb` | Công cụ dim, cập nhật tự động, menu, cài đặt |
| `src/hp_auto_dim/tracking.rb` | Theo dõi thay đổi model, cache, tra cứu entity |
| `src/hp_auto_dim/ui/settings.html` | Cửa sổ Cài đặt |
| `src/hp_auto_dim/icons/` | Icon thanh công cụ |
| `src/hp_auto_dim/README_2.17.1.txt` | Ghi chú phiên bản đi kèm gói cài |
| `dist/` | File `.rbz` đã đóng gói |
| `scripts/build_rbz.sh` | Đóng gói `src/` thành `dist/HP_AutoDim_v<phiên bản>.rbz` |
| `docs/LICH_SU_LAM_VIEC.md` | Quá trình sửa lỗi, nguyên nhân, cách kiểm tra |
| `test/` | Bộ giả lập SketchUp API và các ca kiểm tra |

## Đóng gói bản mới

```bash
# sửa PLUGIN_VERSION trong src/hp_auto_dim.rb, rồi:
scripts/build_rbz.sh
```

## Kiểm tra

Không cần SketchUp: bộ giả lập trong `test/support/sketchup_mock.rb` thay cho SketchUp Ruby API.

```bash
ruby test/run_all.rb                 # kiểm tra mã nguồn trong src/
HP_SRC=/đường/dẫn/src ruby test/run_all.rb   # kiểm tra một bản khác (vd gói .rbz đã giải nén)
```

## Lệnh trong menu Extensions > HP Auto Dim

- **Dim liên tiếp**, **Dim cắt**, **Kích thước đối tượng**, **Kích thước cánh + tim lỗ**
- **Chọn dim**, **Đo nhanh**
- **Cập nhật kích thước**: vẽ lại dim của scene đang xem
- **Tự động cập nhật khi đối tượng thay đổi**: bật/tắt
- **Quản lý** › Gom tag DIM vào thư mục HP DIM · Kiểm tra hiệu năng (lag) · Xóa TẤT CẢ kích thước HP (mọi scene, có hỏi lại)
- **Cài đặt**: cửa sổ chia nhóm, có giải thích từng mục
- **Thông tin**

Thanh công cụ: Dim liên tiếp, Dim cắt, Kích thước đối tượng, Cánh + tim lỗ | Chọn dim, Đo nhanh | Cập nhật kích thước, Cài đặt.

Trong công cụ Dim cắt: **Tab** đổi chế độ tính, **Ctrl** (Mac: Option) đổi cắt mặt trước / cắt giữa chiều sâu, phím mũi tên khóa trục, gõ số + Enter ở ô VCB để cắt tại cao độ Z.

## Lịch sử phiên bản

Chi tiết từng bản nằm trong [`src/hp_auto_dim/README_2.17.1.txt`](src/hp_auto_dim/README_2.17.1.txt). Tóm tắt:

| Bản | Nội dung chính |
|---|---|
| 2.17.1 | Sửa dim nhảy về gốc toạ độ khi tủ được gom vào group mới sau khi đã dim |
| 2.17.0 | Bảng Cài đặt mới; bỏ "Hiển thị kích thước khi chọn" và "Xóa kích thước (scene hiện tại)"; không tự sửa model khi có thao tác dở; sửa dim lệch khi dời cả tủ lẫn nhóm dim |
| 2.16.7 | Sửa lỗi dim nhảy lung tung khi sửa đồ trong group lớn |
| 2.16.6 | Chặn các tình huống làm hỏng file; Dim cắt dim được mặt trước cánh ở scene Front |
| 2.16.5 | Dim cắt ở scene nhìn thẳng; dim vào trong đối tượng; giữ nhóm dim của bản copy |
| 2.16.4 | Gom tag DIM vào thư mục "HP DIM" |
| 2.16.3 | Không chạy gì khi đang xoay/zoom; lệnh Kiểm tra hiệu năng |
| 2.16.2 | Xóa dim rồi thì không bị tạo lại |
| 2.16.1 | Tối ưu hiệu năng, giảm giật/đơ |
| 2.16.0 | Bản gốc |
