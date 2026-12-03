TEST_DATA =<<~DATA.lines.map(&:strip)
#####
#####
#####
#####
#####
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

def part2(data)
end

puts part1(TEST_DATA)
puts part1(REAL_DATA)
puts part2(TEST_DATA)
puts part2(REAL_DATA)