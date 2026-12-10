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

def calculate_board(data)
  rv = 0
  data.each_with_index do |row, y|
    row.each_with_index do |val, x|
      base = case val
        when "|" then 2
        when "-" then 3
        when "F" then 5
        when "7" then 7
        when "L" then 11
        when "J" then 13
        when ".", "#" then 0
        else
          raise "unknown symbole #{val}"
        end
      factor = (1 + y + 1000*x)
      rv += base * factor
    end
  end
  rv
end

VALID_MOVES = {
  "|" => [-1i, 1i],
  "-" => [-1,  1],
  "F" => [1i,  1],
  "7" => [1i, -1],
  "L" => [1,  -1i],
  "J" => [-1, -1i],
}

def invalid?(data, pos)
  pos.imag < 0 || pos.imag >= data.size || pos.real < 0 || pos.real >= data[pos.imag].size
end
# require 'debug'
# def valid_change?(data, pos, val)
#   VALID_MOVES[val].all? do |delta|
#     npos = pos + delta
#     return false if invalid?(data, npos)
#     nval = data[npos.imag][npos.real]
#     VALID_MOVES[nval].any? {|nd| nd == -delta}
#   end
# end
MOVES = [1, -1, 1i, -1i]
require 'debug'
def transitions(data, pos, allow_to_dot)
  v = v(data, pos)
  return [] unless v == "."
  must = []
  blocked = []

  MOVES.each do |delta|
    npos = pos + delta
    if invalid?(data, npos) || data[npos.imag][npos.real] == "#"
      blocked.push(delta) 
    else 
      nv = data[npos.imag][npos.real]
      if VALID_MOVES[nv]
        if VALID_MOVES[nv].include?(-delta)
          must.push(delta)
        else
          blocked.push(delta)
        end
      end
    end
  end

  # raise "Too many must #{must} #{pos} #{data}" if must.size > 2
  # raise "Too many blocked #{blocked} #{pos}\n#{data.map(&:join).join("\n")}" if blocked.size > 2
  return [move_from_deltas(must)] if must.size == 2
  moves = MOVES - blocked
  return [move_from_deltas(moves)] if moves.size == 2

  return [] unless allow_to_dot
  VALID_MOVES.keys.select {|k| (VALID_MOVES[k] & blocked).empty? && (must.empty? || (VALID_MOVES[k] & must) == must) }
end

def move_available?(board)
  if inner_loop(board)
    return false
  end
  board.each_with_index do |row, y|
    row.each_with_index do |val, x|
      return false if val == "." && transitions(board, x + 1i * y, true).empty?
    end
  end
  true
end

def move_from_deltas(deltas)
  VALID_MOVES.keys.select{|k| (VALID_MOVES[k] & deltas).size == 2}.first
end

def force_board(data)
  loop do
    changed = false
    data.each_with_index do |r, y|
      r.each_with_index do |v, x|
        pos = x + 1i * y
        t = transitions(data, pos, false)
        if t.size == 1
          changed = true
          data[y][x] = t[0][0]
        end
      end
    end
    break unless changed
  end
  data
end

def part1(data)
  data = force_board(data)
  # puts data.map{|r| r.join}.join("\n")
  # puts
  calculate_board(data)
end
def trace?(val)
  VALID_MOVES.keys.include?(val)
end

require 'debug'
require 'algorithms'

def start(data)
  data.each_with_index do |r, y| 
    r.each_with_index do |c, x| 
      return x + 1i*y if trace?(c)
    end
  end
end
def v(data, pos)
  data[pos.imag][pos.real]
end

def inner_loop(board)
  cells = board.sum { |r| r.count { |c| c != "#" } }
  seen = Set.new

  board.each_with_index do |row, y|
    row.each_with_index do |val, x|
      pos = x + 1i*y
      next if val == "#" || val == "." || seen.include?(pos)
      loop_cells = Set[pos]
      ends,_ = walk(board, pos, loop_cells)   # walk fills loop_cells
      seen.merge(loop_cells)                # don't re-walk this fragment
      return true if ends.empty? && loop_cells.size < cells
    end
  end
  false
end
require 'set'
def walk(board, pos, visited=nil)
  visited ||= Set.new([pos])
  to_check = [pos]

  rv = []
  while to_check.any? do
    pos = to_check.shift
    val =v(board, pos)
    VALID_MOVES[val].each do |d|
      npos = pos + d
      next if visited.include?(npos)
      visited.add(npos)
      m = v(board, npos)

      if m == "."
        rv.push(npos)
      else
        to_check.push(npos)
      end
    end
  end
  [rv, visited]
end
require 'set'
def fill_board(data)
  # find starting point (e.g. a connection)
  # from starting point walk to next "."
  # find all valid tranisitions at that dot
  # check all transitions for that dot
  # Done when dot count is 0
  to_check = Containers::PriorityQueue.new
  to_check.push([data, start(data), data.sum{|r|r.sum{|c| c == "." ? 1 : 0}}], 0)
  checked = Set.new
  until to_check.empty? do
    board, pos, dot_count = to_check.pop
    # deltas = VALID_MOVES[val]
    # debugger
    next if checked.include?(board)
    return board if dot_count == 0
    checked.add(board)
    next_pos, _ = walk(board, pos)
    next_pos.each do |npos|
      transitions(board, npos, true).each do |t|
        nboard = board.map{|r|r.dup}
        nboard[npos.imag][npos.real] = t
        force_board(nboard)
        next unless move_available?(nboard)
        # puts "setting #{npos} to #{t}" if rand(100) == 0
        dc = nboard.sum{|r|r.sum{|v| v == "." ? 1 : 0 }}
        to_check.push([nboard, npos, dc], -dc)
        puts "\n"+ nboard.map(&:join).join("\n") if rand(5_00) == 0
      end
    end
  end
  raise "nothing burger"
end

def part2(data)
  board = fill_board(data)
  puts board.map(&:join).join("\n")
  puts
  calculate_board(board)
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
