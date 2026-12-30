require "spin_fake"

puts "version=#{SpinFake::VERSION}"
puts "init_count=#{SpinFake.init_count}"
puts "ascii=#{SpinFake.label("ruby")}"
puts "trimmed=#{SpinFake.label("  spinel  ")}"
puts "unicode=#{SpinFake.label("ルビー ruby")}"
puts "tags=#{SpinFake.join_tags(["ruby", "", "  ", "ルビー", nil, "native"])}"
puts "empty_tags=#{SpinFake.join_tags([])}"

begin
  SpinFake.label("   ")
  puts "blank_error=missed"
rescue ArgumentError => e
  puts "blank_error=#{e.message}"
end

begin
  SpinFake.label(nil)
  puts "nil_error=missed"
rescue ArgumentError => e
  puts "nil_error=#{e.message}"
end
