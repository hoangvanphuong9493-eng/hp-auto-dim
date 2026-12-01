HP AUTO DIM 2.17.1

Sửa lỗi dim nhảy về gốc toạ độ:
- Nguyên nhân: tạo dim khi tủ/giường đang nằm ngoài cùng, sau đó tủ được gom
  vào một group/component mới (Make Group, hoặc plugin khác). Plugin chỉ cộng
  vị trí của tủ BÊN TRONG group mới, quên vị trí của chính group đó, nên điểm
  dim bị kéo về phía gốc toạ độ (đoạn dim dài hàng chục mét).
- Giờ mỗi điểm dim được tính bằng cách lần ngược từ chi tiết lên MỌI cấp group
  cha hiện tại. Gom tủ vào group, lồng nhiều cấp, tách ra lại (explode), dời cả
  group cha... dim vẫn đúng chỗ. Áp dụng cho Dim liên tiếp, Dim cắt, Kích thước
  đối tượng, Kích thước cánh + tim lỗ.
- Component dùng nhiều lần: điểm dim vẫn bám đúng bản đã chọn.
- Chỉ dời group cha (tủ bên trong không đổi) cũng làm dim cập nhật.
- DIM đã bị nhảy trong file cũ: mở từng scene, bấm "Cập nhật kích thước".

HP AUTO DIM 2.17.0

Giao diện:
- Bảng Cài đặt mới: cửa sổ chia nhóm (Cập nhật tự động, Đường dim và chân dim,
  Dim cắt và Dim liên tiếp, Kích thước đối tượng, Kích thước cánh và tim lỗ),
  có giải thích từng mục, báo lỗi ngay ô nhập sai, nút Khôi phục mặc định.
  Có thể nhập số thập phân bằng dấu phẩy (18,5).
- Bỏ chức năng "Hiển thị kích thước khi chọn" và "Xóa kích thước (scene hiện
  tại)". Lệnh "Xóa TẤT CẢ kích thước HP" chuyển vào menu Quản lý và hỏi lại
  trước khi xóa.
- Thanh công cụ: Dim liên tiếp, Dim cắt, Kích thước đối tượng, Cánh + tim lỗ |
  Chọn dim, Đo nhanh | Cập nhật kích thước, Cài đặt.
- Menu gọn hơn; các lệnh ít dùng nằm trong menu con "Quản lý".

An toàn cho file:
- Không tự sửa model khi đang có một thao tác chưa kết thúc (của công cụ
  SketchUp như Move/Push-Pull hoặc của plugin khác).
- Dim được cập nhật ngay sau khi xong một lần Move/Push-Pull (không cần quay
  về công cụ Chọn), nhưng không bao giờ chen vào giữa thao tác.
- Không chuyển tag vào thư mục trong lúc tự cập nhật; không ghi dữ liệu lên
  thư mục tag.
- Không để lại nhóm dim rỗng.
- Bỏ lớp overlay "kích thước khi chọn" (không còn đăng ký overlay nào).

Sửa lỗi dim khi thay đổi đối tượng:
- Dời cả đối tượng lẫn nhóm dim cùng lúc: dim không còn bị lệch gấp đôi.
- Copy đối tượng cùng nhóm dim rồi xóa nhóm gốc: bản copy không còn bị coi là
  nhóm của bộ dim.
- Thay đổi bên trong group mà SketchUp không báo: vẫn nhận ra nhờ so cả hộp bao.
- Nút "Cập nhật kích thước": nếu đang có thao tác dở hoặc đang mở group thì
  báo để hoàn tất trước, không vẽ dim sai chỗ.

HP AUTO DIM 2.16.7

Sửa lỗi DIM nhảy lung tung:
- Điểm dim chọn trên chi tiết (ván, cánh...) bám theo VỊ TRÍ TRONG CHI TIẾT đó.
  Trước đây điểm được tính theo tỉ lệ % hộp bao của group ngoài cùng (cả tủ /
  cả phòng), nên thêm/sửa bất kỳ thứ gì trong group đó cũng làm dim trượt.
- Điểm không nằm trên chi tiết nào: giữ khoảng cách cố định (mm) tới mép gần
  nhất của hộp bao đối tượng, không theo tỉ lệ %.
- DIM đã nhảy sai: mở từng scene và bấm "Cập nhật kích thước" để vẽ lại đúng chỗ.

HP AUTO DIM 2.16.6

An toàn cho file (chống lỗi file / văng SketchUp):
- Chỉ tự cập nhật DIM khi đang ở công cụ Chọn (hoặc xoay/zoom) và không mở
  group nào. Đang dùng Move, Push/Pull, công cụ dim... hoặc đang mở group thì
  chờ, khi xong mới cập nhật.
- Không chèn thao tác cập nhật ngay sau Undo/Redo (Undo đã tự trả DIM về đúng);
  chờ lần sửa tiếp theo.
- Vẽ lại DIM trong chính nhóm cũ, không sinh nhóm/definition mới mỗi lần cập
  nhật (trước đây file phình dần vì definition rác).

Dim cắt:
- Mặc định cắt MẶT TRƯỚC: đường cắt lùi 0.5-2mm vào trong vật liệu nên bắt
  được mép cánh khi đứng ở scene Front. Nhấn Ctrl (Mac: Option) trong lúc dùng
  công cụ để đổi sang cắt GIỮA CHIỀU SÂU (đợt, vách bên trong). Nếu cách đang
  chọn không đủ 2 mặt, tự thử cách còn lại.
- Section Plane không cắt qua tủ (ví dụ đặt phía trước tủ): tự cắt theo điểm
  đã click thay vì báo lỗi.
- Thông báo lỗi ghi rõ số mặt cắt được và cách xử lý; chi tiết in ra Ruby Console.

HP AUTO DIM 2.16.5

Dim cắt:
- Scene nhìn thẳng (Front/Back/Left/Right/Top) không có Section Plane: đường
  cắt tự đi vào giữa chiều sâu của tủ (như một mặt cắt ảo) nên cắt được cả
  đợt/vách lùi vào trong hoặc nằm sau cánh; dim vẫn đặt ở mặt trước.
- Click điểm cuối hụt mặt cuối (trong vòng ~12 pixel): tự hút vào mặt đó,
  không còn báo "Đường cắt chưa đi qua đủ bề mặt" / thiếu điểm cắt cuối.
- Điểm đầu/cuối nằm đúng trên mặt không còn bị bỏ sót do sai số hình học.

Kích thước đối tượng:
- Cài đặt mới "Kích thước đối tượng: vị trí dim" = Ngoài đối tượng / Trong
  đối tượng, và "offset vào trong (mm)". Dim trong đối tượng nằm trên mặt hướng
  về phía camera lúc tạo dim, cách mép một khoảng offset.

Sửa lỗi:
- Copy đối tượng cùng nhóm DIM: nhóm DIM bản copy không còn bị xóa khi bản
  gốc tự cập nhật.

Ghi chú SketchUp 2026: plugin chưa được ký số (bản gốc cũng vậy). Nếu SketchUp
không nạp plugin, vào Extension Manager > biểu tượng bánh răng > Loading Policy,
chọn "Approve Unidentified Extensions" rồi khởi động lại SketchUp.

HP AUTO DIM 2.16.4

Gọn bảng Tags:
- Tất cả tag DIM nằm trong một thư mục tag "HP DIM"; bên trong mỗi Scene có
  một tag riêng (HP_DIM_<tên scene>). Cần SketchUp 2021 trở lên; SketchUp 2020
  không có thư mục tag nên tag vẫn nằm ngoài cùng như cũ.
- Tag DIM cũ được tự gom vào thư mục khi tạo DIM mới; hoặc dùng lệnh
  Extensions > HP Auto Dim > "Gom tag DIM vào thư mục HP DIM" để gom ngay.
- Tắt mắt thư mục "HP DIM" để ẩn TOÀN BỘ dim một lần (giúp xoay mượt khi dựng
  hình), bật lại khi cần xem/xuất bản vẽ. Thao tác này không làm tính lại DIM.
- Tag DIM mà bạn tự chuyển sang thư mục khác sẽ được giữ nguyên ở đó.

HP AUTO DIM 2.16.3

Chống khựng màn hình khi xoay/pan/zoom:
- Không kiểm tra/cập nhật DIM khi camera đang chuyển động; việc cập nhật được
  để lại tới khi camera đứng yên.
- Lớp hiển thị "kích thước khi chọn" (overlay) chỉ được đăng ký khi bật tính
  năng đó, và tắt hẳn khi tắt tính năng (trước đây được gọi ở mọi khung hình).
- Chỉ theo dõi các nhóm/component có liên quan tới DIM, không gắn observer lên
  mọi definition của model.
- Thêm lệnh "Kiểm tra hiệu năng (lag)" trong menu Extensions > HP Auto Dim.

HP AUTO DIM 2.16.2

Sửa lỗi:
- Xóa DIM của một đối tượng (xóa cả nhóm DIM hoặc xóa hết dim trong nhóm) thì
  bộ DIM đó ngừng theo dõi hẳn: đổi kích thước đối tượng KHÔNG tạo lại DIM.
  Trước đây các bộ DIM tạo từ bản cũ (không lưu số dim) vẫn bị vẽ lại.
- Xóa bớt một vài dim trong nhóm: phần còn lại được giữ nguyên, không tự cập
  nhật nữa (như trước).

HP AUTO DIM 2.16.1 (bản tối ưu hiệu năng, dựa trên 2.16.0)

Cài đặt: Extension Manager > Install Extension > chọn HP_AutoDim_v2.17.1.rbz,
rồi khởi động lại SketchUp. Dữ liệu DIM của các model cũ dùng tiếp được.

Tối ưu chống giật/đơ trong 2.16.1:
- Tra cứu entity theo persistent id (mỗi lần gọi SketchUp duyệt cả model) được
  gom thành một lượt và nhớ lại; poll 3 giây không còn quét model lặp lại.
- Dim cắt/Dim liên tiếp chỉ tính lại khi đối tượng nằm gần đường đo thay đổi,
  không còn tính lại TẤT CẢ bộ dim cắt của scene sau mỗi chỉnh sửa bất kỳ.
- Dấu vân tay definition dựa vào bộ đếm thay đổi của observer, không đọc lại
  mọi đỉnh của mọi mặt; theo dõi definition bằng danh sách phẳng thay vì duyệt
  cả cây group/component sau mỗi lần thêm/di chuyển group.
- Dim cắt: kiểm tra mặt phẳng trước khi gọi các lệnh API khác cho từng mặt.
- Cài đặt được đọc một lần và giữ trong bộ nhớ.
- Tự cập nhật chạy 1 giây sau thao tác CUỐI (tối đa 4 giây), không chen giữa
  chuỗi thao tác liên tục.
- Hiển thị kích thước khi chọn nhiều đối tượng: hộp bao chỉ tính lại khi vùng
  chọn/model đổi, không tính lại mỗi khung hình khi xoay/zoom.
- Lỗi lặp lại trong vẽ/observer chỉ ghi một lần vào Ruby Console.

Lưu ý: Dim cắt chế độ "từ đáy đối tượng" + "chỉ tính chi tiết nhìn thấy": nếu
đặt thêm vật che khuất ở xa đường cắt, bấm "Cập nhật kích thước" để tính lại.

------------------------------------------------------------------------------
HP AUTO DIM 2.16.0

Cài đặt:
1. Trong SketchUp, mở Extension Manager > Install Extension.
2. Chọn HP_AutoDim_v2.16.0.rbz để cập nhật HP Auto Dim hiện có.
3. Khởi động lại SketchUp để nạp đúng mã, observer và timer của bản mới.

Yêu cầu SketchUp 2020 trở lên trên Windows/macOS.
Chức năng overlay hiển thị kích thước khi chọn cần SketchUp 2023 trở lên.
Giữ nguyên tên extension và thư mục hp_auto_dim để cập nhật bản 2.15.0.

Đã sửa:
- Tách bộ DIM đối tượng/cánh theo ID scene: tạo tại scene B không thay bộ ở A.
- Theo dõi tag bằng ID; khôi phục liên kết tag đã đổi tên của dữ liệu 2.15.0
  từ nhóm DIM có sẵn, không tạo lại tên cũ khi còn tag đó.
- Cập nhật DIM không ép bật tag, không ghi lại visibility của tag có sẵn
  trong các scene, không đổi tên hoặc chuyển thư mục tag.
- Dựng nhóm DIM mới trước khi thay nhóm cũ. Dựng lỗi hoặc kết quả rỗng
  không xóa bộ DIM cũ. Lỗi tự động được ghi vào Ruby Console/status bar.
- Khi lỗi lưu dữ liệu trong cập nhật tự động, bỏ nhóm tạm và giữ DIM cũ;
  tránh abort thao tác transparent làm mất thao tác sửa model của người dùng.
- Xóa DIM theo scene vẫn hoạt động sau khi đổi tên scene/tag; chỉ xóa các
  DIM/nhóm có dấu sở hữu HP, giữ DIM tự tạo của người dùng trên cùng tag.
- Các nhóm DIM đã ngừng theo dõi do sửa tay vẫn có thể xóa bằng lệnh Xóa DIM.
- Dùng đúng enum của SketchUp khi đặt chữ DIM. Thay cài đặt tọa độ chữ theo
  mm vốn không được API text_position hỗ trợ bằng Giữa/Ngoài đầu/Ngoài cuối.
- Lưu cài đặt áp dụng ngay cho các bộ DIM thuộc scene đang xem; kiểm tra
  giá trị số trước khi ghi đè cài đặt.

Tối ưu:
- Cache hình học theo definition, dùng chung giữa các bộ DIM/instance.
- Observer ghi nhận thay đổi mặt/cạnh/đỉnh bên trong và definition lồng;
  không chỉ dựa vào hộp bao và số phần tử.
- Không bỏ qua phần cây còn lại sau giới hạn 4.000 group/component cũ.
- Cache được dùng lại khi definition không thay đổi. Nếu đăng ký observer
  không thành công, đọc lại hình học để tránh cache sai.
- Lập chỉ mục nhóm DIM trong một lượt cập nhật để giảm quét entities lặp lại.
- Cache/timer riêng cho từng model; timer không cập nhật nhầm model khác;
  dọn runtime khi model đóng và kiểm tra lại cờ auto update trước khi chạy.
- Giữ debounce 1 giây, poll nhẹ 3 giây và giới hạn preview có sẵn.

Về dòng tag đổi vị trí trong bảng Tags:
Plugin không điều khiển thứ tự sắp xếp của bảng Tags. Bản này giảm các nguyên
nhân từ plugin bằng cách không tạo lại/đổi tên tag đang tồn tại và không ép
bật/tắt visibility trong mỗi lần cập nhật. Nếu bảng sắp xếp theo trạng thái
hiện/ẩn, dòng vẫn có thể đổi vị trí theo SketchUp; thử sắp xếp theo Name.

Kiểm tra:
42 kiểm tra hồi quy Ruby/API giả lập đạt, gồm DIM đối tượng, DIM cắt trên các
mặt chữ nhật, DIM liên tiếp, nhận diện tim lỗ, tag/scene, cache và lỗi dựng/lưu.
Đã kiểm tra đăng ký extension, khởi tạo observer/timer với API giả lập,
cú pháp Ruby và tính toàn vẹn gói RBZ.
Chưa nghiệm thu giao diện, raytrace hoặc Undo/Redo native trong SketchUp Desktop.

Nên kiểm tra trên model thực:
- Bật/tắt và đổi tên tag DIM, chuyển scene rồi cập nhật.
- Cùng đối tượng tạo DIM ở hai scene, đổi tên scene rồi xóa DIM hiện tại.
- Di chuyển lỗ/chi tiết bên trong, đổi kích thước, xoay và mirror đối tượng.
- DIM cắt/liên tiếp, cài đặt chữ, Undo/Redo và nhóm/component lồng nhau.
