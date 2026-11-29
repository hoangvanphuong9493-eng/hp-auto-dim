# Chạy mọi ca kiểm tra (mỗi ca một tiến trình Ruby riêng). Dùng: ruby test/run_all.rb
cases = Dir[File.join(__dir__, 'cases', '*_test.rb')].sort
failed = cases.reject do |c|
  puts "\n=== #{File.basename(c)}"
  system(RbConfig.ruby, c)
end
puts "\n#{cases.size - failed.size}/#{cases.size} nhóm kiểm tra đạt"
exit(failed.empty? ? 0 : 1)
