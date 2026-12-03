TEST_DATA =<<~DATA.lines.map(&:strip)
#######
#######
#######
#######
#######
#######
#######
DATA
REAL_DATA = File.read('day3.txt').lines.map(&:strip)

def part1(data)
  trees = 0
  rows = data.size
  (0..rows).each do |x|
    (0..rows).each do |y|
      # puts "Checking position (#{x}, #{y})"
      (1...rows).each do |i|
        if data[x+i] && data[x][y] == "#" && data[x+i][y] == "#" && data[x+i][y+i] == "#" && data[x][y+i] == "#"
          # puts "Found tree at position (#{x}, #{y}) with offset #{i}"
          trees += 1
        end
      end
    end
  end

  trees
end

require 'set'
def part2(data)
  trees = Set.new
  rows = data.size
  (0..rows).each do |x|
    (0..rows).each do |y|
      next unless rows[x][y] != "#"
      (x...rows).each do |x1|
        (y...rows).each do |y1|
          v = calc(data, x, y, x1, y1)
          if v
            # puts "Found tree at position (#{x}, #{y}) with offset #{x1}, #{y1}"
            trees.add(v)
          end
        end
      end
    end
  end
  trees.size
end

def calc (data, x, y, x1, y1)
  # puts "Checking calc with x=#{x}, y=#{y}, x1=#{x1}, y1=#{y1}"
  # puts "Data at (x, y): #{data[x] && data[x][y]}"
  # puts "Data at (x1, y2): #{data[x1] && data[x1][y1]}"
  # puts "Data at (x+dy, y+dx): #{data[x+dy] && data[x+dy][y+dx]}"
  # puts "Data at (x+dx+dy, y+dy+dx): #{data[x+dx+dy] && data[x+dx+dy][y+dy+dx]}"
  return false if x == x1 && y == y1
  return false unless data[x] && data[x][y] == "#"
  return false unless data[x1] && data[x1][y1] == "#"
  
  dx = x1 - x
  dy = y1 - y
  # puts "dx=#{dx}, dy=#{dy}"
  return false if y-dx < 0
  return false unless data[x+dy] && data[x+dy][y-dx] == "#"
  return false unless data[x+dy+dx] && data[x+dx+dy][y+dy-dx] == "#"
  [[x,y], [x1, y1], [x+dy, y-dx], [x+dx+dy, y+dy-dx]].sort
end

# puts part1(TEST_DATA)
# puts part1(REAL_DATA)
# puts calc(TEST_DATA, 0, 1, 4,1).inspect
puts part2(TEST_DATA)
puts part2(REAL_DATA)