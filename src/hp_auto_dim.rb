# encoding: UTF-8
require 'sketchup.rb'
require 'extensions.rb'

module HP
  module AutoDim
    PLUGIN_ID      = 'HP_AutoDim'.freeze
    PLUGIN_NAME    = 'HP Auto Dim'.freeze
    PLUGIN_VERSION = '2.16.7'.freeze

    unless file_loaded?(__FILE__)
      if Sketchup.version.to_i < 20
        UI.messagebox('HP Auto Dim 2.16.7 yêu cầu SketchUp 2020 trở lên.')
      else
        ex = SketchupExtension.new(PLUGIN_NAME, 'hp_auto_dim/main')
        ex.version     = PLUGIN_VERSION
        ex.creator     = 'HP'
        ex.copyright   = '2026'
        ex.description = 'Dim liên tiếp, dim cắt, kích thước cánh/lỗ, đo nhanh. Kích thước nằm trong thư mục tag HP DIM, mỗi Scene một tag riêng và tự cập nhật theo đối tượng.'
        Sketchup.register_extension(ex, true)
      end
      file_loaded(__FILE__)
    end
  end
end
