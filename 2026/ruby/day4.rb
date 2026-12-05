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
  calc(data.join)
end

require 'set'
def possibilites(str, len)
  vals = Hash.new{|h, k| h[k] = Set.new}
  str.chars.each_with_index do |c, i|
    unless c == "?"
      idx = i % len
      vals[idx].add(c)
    end
  end
  vals
end

def calc(str)
  i = 0
  loop do
    i +=1
    pos = possibilites(str, i)
    return i if pos.values.all? {|v| v.size == 1 }
  end
end
puts "#{part1(TEST_DATA)} == 16"
puts part1(REAL_DATA)

TEST_DATA_2 =<<~DATA.lines.map(&:strip)
rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
DATA
puts "#{part2(TEST_DATA_2)} == 16"
puts part2(REAL_DATA)