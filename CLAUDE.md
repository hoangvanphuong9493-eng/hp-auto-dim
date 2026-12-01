# Nguyên tắc làm việc với HP Auto Dim

Người dùng yêu cầu: **phần nào đang ổn định thì không sửa**. Tránh trường hợp thêm chức năng hoặc sửa lỗi lại làm hỏng những gì đang chạy tốt.

## Khi sửa lỗi hoặc thêm chức năng

- Chỉ sửa đúng phần liên quan tới lỗi / chức năng được yêu cầu. Không tiện tay tối ưu, đổi tên, sắp xếp lại hay "làm đẹp" code khác.
- Không đổi giá trị mặc định của cài đặt, không đổi giao diện, menu, thanh công cụ nếu người dùng không yêu cầu.
- Chức năng mới làm thay đổi hành vi đang có thì đặt sau một tùy chọn, mặc định giữ hành vi cũ.
- Không đổi định dạng dữ liệu đã lưu trong model (thuộc tính `HP_AutoDim` / `sets` trên model, `set` trên nhóm dim, `owned_tag` trên tag): chỉ thêm khóa mới, không bỏ hoặc đổi nghĩa khóa cũ, để file cũ vẫn dùng được.
- Nếu buộc phải sửa vào phần dùng chung (ví dụ tính vị trí điểm dim), phải chứng minh bằng kiểm tra rằng các trường hợp cũ cho đúng kết quả như trước.

## Kiểm tra bắt buộc

1. Trước khi sửa: `ruby test/run_all.rb` phải đạt hết.
2. Thêm ca kiểm tra cho lỗi vừa sửa. Ca đó phải **LỖI với bản cũ** (`HP_SRC=<src của bản cũ> ruby test/cases/<ca>_test.rb`) và **ĐẠT với bản mới**.
3. Sau khi sửa: `ruby test/run_all.rb` đạt hết, chạy thêm bằng Ruby 3.2 (`/opt/rbenv/versions/3.2.6/bin/ruby` nếu có) vì SketchUp 2024–2026 dùng Ruby 3.2.
4. Đóng gói `scripts/build_rbz.sh`, giải nén gói và chạy lại kiểm tra với `HP_SRC=<thư mục giải nén>`.

## Phần nhạy cảm (đã từng gây lỗi, sửa phải rất cẩn thận)

- Tự cập nhật dim: `safe_to_update?`, `schedule_update`, `refresh_all`, thao tác transparent, xử lý sau Undo. Sửa sai dễ làm hỏng file hoặc văng SketchUp.
- Tính vị trí điểm neo: `resolve_anchor`, `resolve_bound`, `resolve_anchor_exact`, `resolve_by_trk`, `owner_world_tr`. Sửa sai làm dim nhảy.
- Vẽ lại nhóm dim: `replace_dims`, `redraw_in_group`, `owned_items`.
- Tag và thư mục tag `HP DIM`.

## Mỗi phiên bản

- Tăng `PLUGIN_VERSION` trong `src/hp_auto_dim.rb`.
- Ghi thay đổi vào `src/hp_auto_dim/README_<phiên bản>.txt`, `README.md` và `docs/LICH_SU_LAM_VIEC.md`.
- Giữ các gói cũ trong `dist/` để người dùng có thể quay lại.
- Người dùng giao tiếp bằng tiếng Việt và không phải lập trình viên: giải thích bằng ngôn ngữ dễ hiểu.
