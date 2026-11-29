require_relative '../support/helper'

# Dim nhảy lung tung (file "A TUYẾN P NGỦ"): group lớn "CT 2" chứa các tấm ván, Dim liên tiếp neo vào ván.
rd = M.definitions.add('CT 2')
pa = make_box(rd.entities, [0, 0, 0], [18, 600, 2400], 'Van trai')
pb = make_box(rd.entities, [882, 0, 0], [18, 600, 2400], 'Van phai')
ct = M.entities.add_instance(rd, Geom::Transformation.translation(Geom::Vector3d.new(1000.mm, 0, 0)))

def anchor(insts, pos)
  tr = HP::AutoDim.inst_product(insts)
  a = { 'path' => insts.map(&:persistent_id), 'p' => (tr.inverse * pos).to_a, 'w' => pos.to_a }
  t = HP::AutoDim.trk_for(M, insts, pos)
  a['trk'] = t if t
  a
end

set = { 'mode' => 'cont', 'anchors' => [anchor([ct, pa], mm(1000, 0, 1200)), anchor([ct, pb], mm(1900, 0, 1200))],
        'axis' => [1.0, 0, 0], 'od' => [0, -1.0, 0], 'dm' => [0, -100.mm, 0], 'perp' => [0, 1.0, 0],
        'skip_mm' => 0.0, 'gap' => 100.0, 'cmode' => 'section', 'cam' => nil }
HP::AutoDim.create_line_set(M, set)
check 'tạo Dim liên tiếp 1000 -> 1900', dims_x == [[1000.0, 1900.0]], dims_x.inspect

M.user_op { make_box(rd.entities, [2000, 0, 0], [600, 600, 2400], 'Tu moi') }
HP::AutoDim.manual_refresh(M)
check 'thêm đồ vào group lớn (hộp bao to ra): dim không nhảy', dims_x == [[1000.0, 1900.0]], dims_x.inspect

M.user_op { pb.transform!(Geom::Transformation.translation(Geom::Vector3d.new(50.mm, 0, 0))) }
tick
check 'dời ván phải 50mm: dim theo đúng ván', dims_x == [[1000.0, 1950.0]], dims_x.inspect

M.user_op { ct.transform!(Geom::Transformation.translation(Geom::Vector3d.new(500.mm, 0, 0))) }
tick
check 'dời cả group lớn 500mm: dim theo', dims_x == [[1500.0, 2450.0]], dims_x.inspect
