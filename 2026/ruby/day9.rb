SIMPLE_DATA =<<~DATA.lines.map(&:strip).map(&:chars)
...
.#.
...
DATA

MEDIUM_DATA =<<~DATA.lines.map(&:strip).map(&:chars)
...#..
......
F...F.
L..7..
......
...#..
DATA

TEST_DATA =<<~DATA.lines.map(&:strip).map(&:chars)
..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
DATA

REAL_DATA = File.read('day9.txt').lines.map(&:strip).map(&:chars)

MOVES = [1, -1, 1i, -1i]
CONNECTS = {
  "|" => [-1i, 1i],
  "-" => [-1,  1],
  "F" => [1i,  1],
  "7" => [1i, -1],
  "L" => [1,  -1i],
  "J" => [-1, -1i],
}
COSTS = { "|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13, "." => 0, "#" => 0}

def calculate_board(cells)
  cells.keys.sum do |pos|
    val = v(cells, pos) 
    val && val.size == 1 ? COSTS[val[0]] * (1 + pos.imag + 1000 * pos.real) : 0
  end
end

def parse(data)
  cells = {}
  data.each_with_index do |row, y|
    row.each_with_index do |val, x|
      pos = x + 1i*y
      cells[pos] = if val == "."
        CONNECTS.keys
      elsif val == "#"
        []
      else
        [val]
      end
    end
  end
  cells
end

def v(cells, pos)
  cells[pos]
end

def dump(cells)
  rows = cells.keys.map(&:imag).max
  cols = cells.keys.map(&:real).max
  rv = ""
  (0..rows).each do |y|
    (0..cols).each do |x|
      v = cells[x + 1i*y]
      rv += v.size == 1 ? v[0] : v.size == 0 ? "#" : "."
    end
    rv += "\n"
  end
  rv
end

def valid_char?(board, pos, char)
  deltas = CONNECTS[char]
  vals = MOVES.map do |m|
    npos = pos + m
    if deltas.include?(m)
      # trying to connect
      # Make sure it's valid
      nvals = v(board, npos)
      next false unless nvals
      # Make sure it can connect
      nvals.any?{|nval| CONNECTS[nval].include?(-m)}
    else
      # trying NOT to connect
      nvals = board[npos]
      !nvals || nvals.empty? || !nvals.all?{|nval| CONNECTS[nval].include?(-m)}
    end
  end
  vals.uniq == [true]
end
require 'debug'
def force_board(board)
  to_check = board.keys
  until to_check.empty? do
    pos = to_check.shift
    next unless board.key?(pos)
    val = v(board, pos)
    next if val.size < 2
    nval = val.select {|f| valid_char?(board, pos, f)}
    if nval != val
      board[pos] = nval
      MOVES.each {|m| to_check.push(pos + m)}
    end
  end
end

def part1(data)
  cells = parse(data)
  force_board(cells)
  # puts dump(cells)
  # puts
  calculate_board(cells)
end

def part2(data)
end

unless ARGV.include?("2")
  v = part1(SIMPLE_DATA)
  raise "Part 1: Expected SIMPLE_DATA to equal 50104 but equaled #{v}" unless v == 50104

  v = part1(MEDIUM_DATA)
  raise "Part 1: Expected MEDIUM_DATA to equal 290521 but equaled #{v}" unless v == 290521

  v = part1(TEST_DATA)
  raise "Part 1: Expected TEST_DATA to equal 1853455 but equaled #{v}" unless v == 1853455

  puts "Part 1 #{part1(REAL_DATA)}"
end

unless ARGV.include?("1")
  v = part2(MEDIUM_DATA)
  raise "Part 2: Expected MEDIUM_DATA to equal 662985 but equaled #{v}" unless v == 662985

  v = part2(TEST_DATA)
  raise "Part 2: Expected TEST_DATA to equal 2663193 but equaled #{v}" unless v == 2663193
  puts "Part 2 #{part2(REAL_DATA)}"
end
