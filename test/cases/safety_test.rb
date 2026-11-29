require_relative '../support/helper'

# Tự cập nhật chỉ được sửa model khi không có thao tác nào đang mở dở.
a = make_box(M.entities, [0, 0, 0], [600, 400, 720], 'A')
M.selection.add(a)
HP::AutoDim.run_obj
M.selection.clear
k = 1.0
grow = -> { k += 0.1; M.user_op { a.transformation = Geom::Transformation.scaling(k, 1, 1) } }
width = -> { dims_x.map { |x1, x2| (x2 - x1).abs }.max }
want = -> { (600 * k).round(1) }

# 1. Plugin khác / công cụ khác đang mở thao tác (start_operation chưa commit)
grow.call
$stats[:refresh] = 0
M.start_operation('thao tác của plugin khác')
UI.run_timers
HP::AutoDim.poll
UI.run_timers
check 'đang có thao tác mở dở: không tự sửa model', $stats[:refresh] == 0 && width.call != want.call
M.commit_operation
UI.run_timers
check 'thao tác kết thúc: dim cập nhật', width.call == want.call, "#{width.call} / #{want.call}"

# 2. Công cụ Move: đang kéo (trạng thái 1) thì chờ; dời xong (trạng thái 0) thì cập nhật luôn
M.tools.use('MoveTool', 0)
grow.call
M.tools.state(1)
$stats[:refresh] = 0
UI.run_timers
check 'Move đang kéo dở: không cập nhật', $stats[:refresh] == 0
M.tools.state(0)
tick
check 'Move xong (vẫn ở công cụ Move): dim cập nhật', width.call == want.call, "#{width.call} / #{want.call}"

# 3. Công cụ Ruby (công cụ dim của plugin hay plugin khác): tự cập nhật chờ, bấm nút thì được
M.tools.use('RubyTool', 0)
grow.call
$stats[:refresh] = 0
tick
check 'đang dùng công cụ Ruby: không tự cập nhật', $stats[:refresh] == 0
HP::AutoDim.manual_refresh(M)
check 'bấm Cập nhật kích thước: cập nhật', width.call == want.call
M.tools.use('SelectionTool', 0)

# 4. Đang mở group
M.active_path = [a]
grow.call
$stats[:refresh] = 0
tick
check 'đang mở group: không cập nhật', $stats[:refresh] == 0
msgs = UI.messages.size
HP::AutoDim.manual_refresh(M)
check 'đang mở group + bấm Cập nhật: báo hoàn tất trước', UI.messages.size == msgs + 1 && $stats[:refresh] == 0
M.active_path = nil
M.notify(:onActivePathChanged)
tick
check 'thoát group: dim cập nhật', width.call == want.call

# 5. Undo: không chèn thao tác ngay sau Undo
$stats[:refresh] = 0
ops = $stats[:operations]
M.notify(:onTransactionUndo)
tick
tick
check 'sau Undo: không chèn thao tác mới', $stats[:operations] == ops
grow.call
tick
check 'sửa tiếp sau Undo: dim cập nhật', width.call == want.call

# 6. Mọi thao tác của plugin đều đóng lại (không để thao tác mở)
check 'không còn thao tác nào của plugin đang mở', !HP::AutoDim.runtime(M)[:op_open]
