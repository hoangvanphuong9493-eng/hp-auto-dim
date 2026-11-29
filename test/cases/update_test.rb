require_relative '../support/helper'

# Kích thước đối tượng trên tủ A (600 x 400 x 720), rồi thay đổi tủ theo nhiều cách.
a = make_box(M.entities, [0, 0, 0], [600, 400, 720], 'A')
M.selection.add(a)
HP::AutoDim.run_obj
M.selection.clear
widths = -> { dims_x.map { |x1, x2| (x2 - x1).abs }.max }
check 'tạo 3 dim cho đối tượng', hp_groups.size == 1 && hp_groups.first.entities.length == 3

M.user_op { a.transformation = Geom::Transformation.scaling(1.5, 1, 1) }
tick
check 'kéo rộng 600 -> 900: dim theo', widths.call == 900.0, widths.call

defs_before = M.definitions.count
5.times do |i|
  M.user_op { a.transformation = Geom::Transformation.scaling(1.5 + 0.1 * (i + 1), 1, 1) }
  tick
end
check '5 lần cập nhật không sinh definition rác', M.definitions.count == defs_before, M.definitions.count - defs_before

# Dời CẢ tủ lẫn nhóm dim cùng lúc (chọn cả hai rồi Move) -> dim không được lệch gấp đôi.
g = hp_groups.first
shift = Geom::Transformation.translation(Geom::Vector3d.new(1000.mm, 0, 0))
M.user_op do
  a.transform!(shift)
  g.transform!(shift)
end
tick
min_x = dims_x.flatten.min
check 'dời cả tủ + nhóm dim 1000mm: dim nằm đúng chỗ tủ', (min_x - 1000).abs < 10, "x nhỏ nhất của dim = #{min_x}, tủ bắt đầu ở 1000"
M.user_op { a.transformation = shift * Geom::Transformation.scaling(1.2, 1, 1) }
tick
check 'sửa tiếp sau khi dời: dim vẫn đúng chỗ, đúng kích thước',
      (dims_x.flatten.min - 1000).abs < 10 && widths.call == 720.0, "#{dims_x.flatten.min} / #{widths.call}"
check 'chỉ còn 1 nhóm dim, không có nhóm rỗng', hp_groups.size == 1 && hp_groups.all? { |x| x.entities.length > 0 }

# Copy nhóm dim (cùng mã bộ dim), rồi xóa nhóm gốc -> bản copy giữ nguyên, bộ dim ngừng theo dõi.
orig = hp_groups.first
copy_def = M.definitions.add_def(Sketchup::ComponentDefinition.new('copy', true))
orig.entities.to_a.each { |d| copy_def.entities.add_dimension_linear(d.p1, d.p2, d.off) }
copy = Sketchup::Group.new(copy_def)
M.entities.insert(copy)
copy.set_attribute('HP_AutoDim', 'set', orig.get_attribute('HP_AutoDim', 'set'))
copy_dims = copy.entities.length
M.user_op { M.entities.erase_entities([orig]) }
tick
M.user_op { a.transformation = shift * Geom::Transformation.scaling(1.4, 1, 1) }
tick
check 'xóa nhóm gốc: bản copy giữ nguyên, không bị vẽ lại theo tủ',
      copy.valid? && copy.entities.length == copy_dims && HP::AutoDim.load_sets(M).empty?

# Bộ dim tạo từ bản cũ (không lưu số dim): xóa rồi đổi kích thước -> không tạo lại
b = make_box(M.entities, [3000, 0, 0], [500, 300, 700], 'B')
M.selection.add(b)
HP::AutoDim.run_obj
M.selection.clear
sets = HP::AutoDim.load_sets(M)
sets.each { |s| s.delete('ndim') }
HP::AutoDim.save_sets(M, sets)
gb = hp_groups.find { |x| x.get_attribute('HP_AutoDim', 'set') == sets.last['id'] }
M.user_op { M.entities.erase_entities([gb]) }
tick
M.user_op { b.transform!(Geom::Transformation.scaling(1.3, 1, 1)) }
tick
check 'xóa dim rồi đổi kích thước: không bị tạo lại', hp_groups.none? { |x| x.get_attribute('HP_AutoDim', 'set') == sets.last['id'] }
