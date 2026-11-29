require_relative '../support/helper'

# Tủ 800 x 400 x 720: 2 hông, đáy, nóc, vách giữa lùi 20mm, 2 cánh phía trước (y = -18..0)
d = M.definitions.add('Tu')
e = d.entities
make_box(e, [0, 0, 0], [18, 400, 720], 'Hong trai')
make_box(e, [782, 0, 0], [18, 400, 720], 'Hong phai')
make_box(e, [18, 0, 0], [764, 400, 18], 'Day')
make_box(e, [18, 0, 702], [764, 400, 18], 'Noc')
make_box(e, [391, 20, 18], [18, 380, 684], 'Vach')
door1 = make_box(e, [0, -18, 0], [398, 18, 720], 'Canh 1')
door2 = make_box(e, [402, -18, 0], [398, 18, 720], 'Canh 2')
cab = M.entities.add_instance(d, Geom::Transformation.new)
view = M.active_view
view.camera.eye = mm(400, -5000, 360)
view.camera.target = mm(400, 0, 360)
$pick_y = -18
$pick_path = [cab, door1]

def cut_tool(x0, y0, x1, y1, place, ctrl = false)
  tool = HP::AutoDim::HPDimTool.new(:cut)
  view = M.active_view
  tool.activate
  tool.onLButtonDown(0, x0, y0, view)
  tool.onMouseMove(0, x1, y1, view)
  tool.onKeyDown(COPY_MODIFIER_KEY, 1, 0, view) if ctrl
  tool.onLButtonDown(0, x1, y1, view)
  tool.onMouseMove(0, place[0], place[1], view)
  tool.onLButtonDown(0, place[0], place[1], view)
end

msgs = UI.messages.size
cut_tool(0, 600, 790, 600, [400, 900]) # click hụt mép phải 10mm
check 'Front: cắt ngang mặt cánh ra dim 2 cánh', dims_x == [[0.0, 398.0], [402.0, 800.0]] && UI.messages.size == msgs, dims_x.inspect

M.user_op { door2.transformation = Geom::Transformation.translation(Geom::Vector3d.new(392.mm, -18.mm, 0)) }
tick
check 'dời cánh 2 sang trái 10mm: dim theo', dims_x == [[0.0, 392.0], [398.0, 790.0]], dims_x.inspect

HP::AutoDim.clear_dims(true)
cut_tool(0, 600, 800, 600, [400, 900], true)
check 'Ctrl: cắt giữa chiều sâu ra dim bên trong tủ', dims_x == [[18.0, 391.0], [409.0, 782.0]], dims_x.inspect

# Section Plane đặt phía trước tủ (không cắt qua tủ): vẫn dim được
HP::AutoDim.clear_dims(true)
M.entities.insert(Sketchup::SectionPlane.new([0, 1.0, 0, 1000.mm]))
cut_tool(0, 600, 800, 600, [400, 900])
check 'Section Plane nằm ngoài tủ: vẫn dim được, không báo lỗi', dims_x == [[0.0, 392.0], [398.0, 790.0]], dims_x.inspect

# Chỉ bộ dim gần chỗ sửa mới phải tính lại
far = make_box(M.entities, [0, 5000, 0], [600, 400, 720], 'Xa')
tick
$stats[:compute_line] = 0
M.user_op { far.transform!(Geom::Transformation.translation(Geom::Vector3d.new(50.mm, 0, 0))) }
tick
check 'sửa đồ ở xa: không tính lại Dim cắt', $stats[:compute_line] == 0, $stats[:compute_line]

# Công cụ Dim liên tiếp: click 3 điểm dọc mặt cánh rồi Enter
HP::AutoDim.clear_dims(true)
chain = HP::AutoDim::HPChainTool.new
chain.activate
chain.onLButtonDown(0, 0, 300, view)
chain.onMouseMove(0, 398, 300, view)
chain.onLButtonDown(0, 398, 300, view)
chain.onMouseMove(0, 300, 200, view)
chain.onLButtonDown(0, 300, 200, view)
chain.onMouseMove(0, 800, 300, view)
chain.onLButtonDown(0, 800, 300, view)
chain.onReturn(view)
check 'Dim liên tiếp 3 điểm', dims_x == [[0.0, 398.0], [398.0, 800.0]], dims_x.inspect
