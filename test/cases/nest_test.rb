require_relative '../support/helper'

# File "C DƯƠNG P NGỦ": tường phòng (Group#313) và các tủ nằm ngoài cùng, ở xa gốc toạ độ.
# Dim liên tiếp neo vào tường và vào tấm ván bên trong tủ. Sau đó các tủ được gom vào một
# group mới có gốc ở góc trong của phòng -> dim từng bị kéo về gốc toạ độ.
room = make_box(M.entities, [20885, 5164, 0], [5155, 4835, 3140], 'Tuong')
cab_def = M.definitions.add('TU QA')
panel = make_box(cab_def.entities, [0, 0, 0], [18, 600, 2400], 'Hong')
panel2 = make_box(cab_def.entities, [582, 0, 0], [18, 600, 2400], 'Hong 2')
cab1 = M.entities.add_instance(cab_def, Geom::Transformation.translation(Geom::Vector3d.new(22000.mm, 5364.mm, 0)))
cab2 = M.entities.add_instance(cab_def, Geom::Transformation.translation(Geom::Vector3d.new(23500.mm, 5364.mm, 0)))

def anchor_at(insts, pos, extra = {})
  tr = HP::AutoDim.inst_product(insts)
  a = { 'path' => insts.map(&:persistent_id), 'p' => (tr.inverse * pos).to_a, 'w' => pos.to_a }.merge(extra)
  t = HP::AutoDim.trk_for(M, insts, pos)
  a['trk'] = t if t
  a
end

edge = panel2.definition.entities.to_a.grep(Sketchup::Face).first.edges.first # cạnh tại x = 582 trong tủ
pts = [
  anchor_at([room], mm(21085, 5364, 1200)),
  anchor_at([cab1, panel], mm(22000, 5364, 1200)),                                   # điểm trên ván
  anchor_at([cab2, panel], mm(23500, 5364, 1200)),                                   # cùng component, bản thứ 2
  anchor_at([cab2, panel2], mm(24082, 5364, 0), 'e' => edge.persistent_id, 'r' => 0.0) # bám cạnh
]
pts[3]['p'] = nil
set = { 'mode' => 'cont', 'anchors' => pts, 'axis' => [1.0, 0, 0], 'od' => [0, -1.0, 0], 'dm' => [0, -300.mm, 0],
        'perp' => [0, 1.0, 0], 'skip_mm' => 0.0, 'gap' => 100.0, 'cmode' => 'section', 'cam' => nil }
HP::AutoDim.create_line_set(M, set)
before = dims_x
check 'tạo Dim liên tiếp: 4 điểm', before.flatten.uniq.size == 4, before.inspect

# Kích thước đối tượng cho tủ 1 (đang nằm ngoài cùng)
M.selection.add(cab1)
HP::AutoDim.run_obj
M.selection.clear
obj_group = hp_groups.last
obj_before = obj_group.entities.to_a.map { |d| [r1(d.p1.x), r1(d.p1.y), r1(d.p2.x), r1(d.p2.y)] }.sort

# Gom 2 tủ vào group mới, gốc ở góc trong phòng (21085, 5364)
grp = make_group_of([cab1, cab2], [21085, 5364, 0], 'Noi that')
HP::AutoDim.manual_refresh(M)
after = hp_groups.first.entities.to_a.map { |d| [r1(d.p1.x), r1(d.p2.x)] }.sort
check 'gom tủ vào group mới: Dim liên tiếp KHÔNG nhảy về gốc toạ độ', after == before.select { |x| after.include?(x) } && after.flatten.min > 20000,
      after.inspect
obj_after = obj_group.valid? ? obj_group.entities.to_a.map { |d| [r1(d.p1.x), r1(d.p1.y), r1(d.p2.x), r1(d.p2.y)] }.sort : []
obj_now = hp_groups.find { |g| g != hp_groups.first }
obj_now_dims = obj_now ? obj_now.entities.to_a.map { |d| [r1(d.p1.x), r1(d.p1.y), r1(d.p2.x), r1(d.p2.y)] }.sort : []
check 'gom tủ vào group mới: Kích thước đối tượng vẫn nằm quanh tủ', obj_now_dims == obj_before, obj_now_dims.inspect

# Dời cả group nội thất 100mm: điểm trên tủ đi theo, điểm trên tường đứng yên
M.user_op { grp.transform!(Geom::Transformation.translation(Geom::Vector3d.new(100.mm, 0, 0))) }
tick
xs = hp_groups.first.entities.to_a.flat_map { |d| [r1(d.p1.x), r1(d.p2.x)] }.uniq.sort
check 'dời group nội thất 100mm: điểm trên tủ đi theo, điểm trên tường đứng yên',
      xs == [21085.0, 22100.0, 23600.0, 24182.0], xs.inspect
obj_moved = hp_groups.find { |g| g != hp_groups.first }.entities.to_a.map { |d| [r1(d.p1.x), r1(d.p1.y), r1(d.p2.x), r1(d.p2.y)] }.sort
check 'dời group nội thất 100mm: Kích thước đối tượng đi theo tủ',
      obj_moved == obj_before.map { |a, b, c, d| [(a + 100).round(1), b, (c + 100).round(1), d] }, obj_moved.inspect

# Tách tủ khỏi group (explode) -> tủ lại nằm ngoài cùng: dim vẫn đúng
M.start_operation('Explode')
[cab1, cab2].each do |c|
  c.parent_entities.detach(c)
  c.instance_variable_set(:@transformation, grp.transformation * c.transformation)
  M.entities.insert(c)
end
M.entities.erase_entities([grp])
M.commit_operation
tick
xs = hp_groups.first.entities.to_a.flat_map { |d| [r1(d.p1.x), r1(d.p2.x)] }.uniq.sort
check 'tách tủ ra lại: dim vẫn đúng', xs == [21085.0, 22100.0, 23600.0, 24182.0], xs.inspect
