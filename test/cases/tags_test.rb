require_relative '../support/helper'

a = make_box(M.entities, [0, 0, 0], [600, 400, 720], 'A')
b = make_box(M.entities, [2000, 0, 0], [600, 400, 720], 'B')
user_tag = M.layers.add('Tuong')
p1 = M.pages.add('Mat bang')
p2 = M.pages.add('Mat dung')
M.pages.selected_page = p1
M.selection.add(a)
HP::AutoDim.run_obj
M.selection.clear
M.pages.selected_page = p2
M.selection.add(b)
HP::AutoDim.run_obj
M.selection.clear
folder_name = ->(t) { t.folder ? t.folder.name : nil }
check 'tag DIM của 2 scene nằm trong thư mục HP DIM',
      folder_name.call(M.layers['HP_DIM_Mat bang']) == 'HP DIM' && folder_name.call(M.layers['HP_DIM_Mat dung']) == 'HP DIM'
check 'tag của người dùng không bị đụng tới', user_tag.folder.nil?
check 'không ghi dữ liệu lên thư mục tag', $stats[:folder_attribute_writes] == 0

# Tự cập nhật phải tạo lại tag (tag bị xóa tay) -> tạo tag, nhưng KHÔNG chuyển thư mục trong lúc tự cập nhật
sets = HP::AutoDim.load_sets(M)
s = sets.find { |x| x['pgid'] == p2.persistent_id }
s['tag'] = 'HP_DIM_Moi'
s.delete('tag_pid')
HP::AutoDim.save_sets(M, sets)
hp_groups.each { |g| g.layer = M.layers[0] if g.get_attribute('HP_AutoDim', 'set') == s['id'] }
M.user_op { b.transform!(Geom::Transformation.scaling(1.2, 1, 1)) }
tick
moi = M.layers['HP_DIM_Moi']
check 'tự cập nhật: tạo tag thiếu, không chuyển thư mục', moi && moi.folder.nil?
HP::AutoDim.organize_tags
check 'lệnh Gom tag: đưa tag đó vào thư mục', folder_name.call(moi) == 'HP DIM'
