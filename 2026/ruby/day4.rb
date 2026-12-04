TEST_DATA =<<~DATA.lines.map(&:strip)
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
DATA
REAL_DATA = File.read('day4.txt').lines.map(&:strip)

def part1(data)
  data.sum{|str| calc(str) }
end

def part2(data)
end

def calc(str)
  chars = str.chars
  uniq_chars = chars.uniq - ["?"]
  return 1 if uniq_chars.size <= 1
  prev_strings = [""]
  chars.each_with_index do |c, i|
    next_strings = []
    possible = c == "?" ? uniq_chars : [c]
    possible.each do |p|
      prev_strings.each do |prev|
        n = prev + p
        next_strings << n
        # puts "Checking #{n} against #{str}"
        return n.size if match?(str, n)
      end
    end
    prev_strings = next_strings
  end
  -1
end

# def calc(str)
#   chars = str.chars.uniq - ["?"]
#   return 1 if chars.size <= 1
#   size = chars.size
#   loop do
#     retu
#     raise "too small!" if size > 8
#     chunks = chars.map{|c| c.split("?")}
#     allchars = chunks.flat_map { |c| [c] * size }
#     # puts "   perming... #{allchars.size} chars with size #{size}"
#     aperms = allchars.permutation(size)
#     # puts "   ***"
#     perms = aperms.to_a
#     # puts "   ..."
#     vals = perms.uniq
#     # puts "   vals.size #{vals.size}"
#     vals.each do |v|
#       next unless v.join.chars.uniq.sort == (str.chars - ["?"]).uniq.sort
#       puts "Checking #{v.join} against #{str} #{v.join.chars.uniq.sort} vs #{str.chars.uniq.sort}"
#       return size if match?(str, v.join)
#     end
#     size += 1
#   end
# end

def smatch?(str, pattern)
  a, b = [str, pattern].map(&:chars).sort_by(&:size)
  (0...a.size).each do |i|
    return false unless a[i] == "?" || b[i] == "?" || a[i] == b[i]
  end
  true
end

def match?(str, pattern)
  if str.size <= pattern.size
    smatch?(str, pattern)
  else
    return false unless smatch?(str, pattern)
    match?(str[pattern.size..-1], pattern)
  end
end

#puts match?("rgbrgbrgbr", "rgb")
#puts match?("rgbrgbrgbr", "rbg")
puts "#{calc("rgbrgbrgbr")} == 3"
# # puts "#{smatch?("vr","?r")}"
puts "#{calc("?rv")} == 2"
puts "#{calc("o??v???y")} == 5"
puts "#{calc("??bg?v??")} == 4"
puts "#{calc("??b?????")} == 1"
puts "#{calc("???????")} == 1"
puts "#{calc("yrg??b")} == 2"


puts "#{part1(TEST_DATA)} == 16"
puts part1(REAL_DATA)
# puts part2(TEST_DATA)
# puts part2(REAL_DATA)