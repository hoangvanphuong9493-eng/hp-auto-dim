require_relative '../support/helper'
require 'json'

# ---- menu & toolbar ----
labels = UI.menus.flat_map(&:labels)
check 'menu không còn "Hiển thị kích thước khi chọn"', labels.none? { |l| l.to_s.include?('Hiển thị kích thước khi chọn') }
check 'menu không còn "Xóa kích thước (scene hiện tại)"', labels.none? { |l| l.to_s.include?('scene hiện tại') }
check 'menu có Cài đặt, Quản lý, Xóa TẤT CẢ', %w[Cài\ đặt Quản\ lý].all? { |l| labels.include?(l) } &&
                                              labels.any? { |l| l.to_s.start_with?('Xóa TẤT CẢ') }
tb = UI.toolbars.find { |t| t.name == 'HP Auto Dim' }
titles = tb.items.map { |c| c == :separator ? '|' : c.title }
expected = ['Dim liên tiếp', 'Dim cắt', 'Kích thước đối tượng', 'Kích thước cánh + tim lỗ', '|',
            'Chọn dim', 'Đo nhanh', '|', 'Cập nhật kích thước', 'Cài đặt']
check 'thanh công cụ đúng thứ tự, không còn 2 nút đã bỏ', titles == expected, titles.join(', ')
missing = tb.items.reject { |c| c == :separator }.flat_map { |c| [c.small_icon, c.large_icon] }.reject { |f| File.exist?(f) }
check 'mọi icon trên thanh công cụ có file', missing.empty?, missing.join(', ')
check 'không đăng ký overlay nào', $stats[:overlays_used] == 0

# ---- settings dialog ----
HP::AutoDim.settings
dlg = UI.dialogs.last
check 'Cài đặt mở cửa sổ HtmlDialog', dlg && dlg.visible? && File.exist?(dlg.file.to_s), dlg && dlg.file
dlg.trigger('ready')
payload = JSON.parse(dlg.scripts.last[/\AHP\.load\((.*)\)\z/m, 1])
check 'cửa sổ nhận đủ giá trị cài đặt', payload['values'].keys.sort == HP::AutoDim::SETTINGS_DEFAULTS.keys.sort
html = File.read(dlg.file, encoding: 'utf-8')
in_html = html.scan(/data-key="([a-z_]+)"/).flatten
check 'mọi cài đặt đều có ô trong giao diện', in_html.sort == HP::AutoDim::SETTINGS_DEFAULTS.keys.sort,
      (HP::AutoDim::SETTINGS_DEFAULTS.keys - in_html).inspect

bad = payload['values'].merge('thick_mm' => '-3', 'step_mm' => 'abc', 'max_dia_mm' => '0')
dlg.trigger('save', JSON.generate(bad))
errs = JSON.parse(dlg.scripts.last[/\AHP\.showErrors\((.*)\)\z/m, 1].to_s) rescue {}
check 'nhập sai: báo lỗi đúng ô, không lưu', errs.keys.sort == %w[max_dia_mm step_mm thick_mm] && dlg.visible? &&
                                            HP::AutoDim.thick_mm == 18.0, errs.inspect

good = payload['values'].merge('obj_inside' => '1', 'obj_inset_mm' => '35,5', 'cut_mode' => 'base',
                               'auto_update' => 0, 'thick_mm' => '20', 'leaf_kw' => ' canh, door ')
dlg.trigger('save', JSON.generate(good))
check 'nhập đúng: lưu và đóng cửa sổ', !dlg.visible?
check 'giá trị được lưu (kể cả số có dấu phẩy)',
      HP::AutoDim.obj_inside? && HP::AutoDim.obj_inset_mm == 35.5 && HP::AutoDim.cut_mode == 'base' &&
      !HP::AutoDim.auto_update? && HP::AutoDim.thick_mm == 20.0 && HP::AutoDim.pref('leaf_kw', '') == 'canh, door'

HP::AutoDim.settings
d2 = UI.dialogs.last
d2.trigger('ready')
v2 = JSON.parse(d2.scripts.last[/\AHP\.load\((.*)\)\z/m, 1])['values']
check 'mở lại thấy giá trị mới', v2['obj_inset_mm'] == 35.5 && v2['cut_mode'] == 'base' && v2['auto_update'] == 0
d2.trigger('cancel')
check 'Hủy đóng cửa sổ', !d2.visible?

# ---- "Xóa TẤT CẢ" asks first ----
HP::AutoDim.set_pref('auto_update', 1)
a = make_box(M.entities, [0, 0, 0], [600, 400, 720], 'A')
M.selection.add(a)
HP::AutoDim.run_obj
M.selection.clear
UI.messagebox_answer = IDNO
HP::AutoDim.clear_dims(true)
check 'Xóa TẤT CẢ: chọn "No" thì không xóa', hp_groups.size == 1
UI.messagebox_answer = IDYES
HP::AutoDim.clear_dims(true)
check 'Xóa TẤT CẢ: chọn "Yes" thì xóa', hp_groups.empty? && HP::AutoDim.load_sets(M).empty?
