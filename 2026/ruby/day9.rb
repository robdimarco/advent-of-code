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
VALID_IF = {
  "|" => [-1i, 1i],
  "-" => [-1,  1],
  "F" => [1i,  1],
  "7" => [1i, -1],
  "L" => [1,  -1i],
  "J" => [-1, -1i],
}

def invalid?(npos, data)
  npos.real < 0 || npos.imag < 0 || npos.real >= data[0].size || npos.imag >= data.size 
end

def get_connectors(pos, data)
  connectors = {}
  [1, -1, 1i, -1i].each do |delta|
    npos = pos + delta
    next if invalid?(npos, data)
    nval = data[npos.imag][npos.real]
    connectors[delta] = [npos, nval] if nval != "#" && (nval == "." || VALID_IF[nval].any?{|n| n == -delta})
  end
  connectors
end

def make_required_connections(data)
  loop do 
    changed = false
    data.size.times do |y|
      data[y].size.times do |x|
        pos = x + 1i*y
        next unless data[pos.imag][pos.real] == "."
        # puts "Checking #{pos}"
        connectors = get_connectors(pos, data)

        change = VALID_IF.keys.select {|k| connectors.keys.size == 2 && (connectors.keys & VALID_IF[k]).size == 2}[0]
        change = VALID_IF.keys.select {|k| (connectors.keys.select{|kk|connectors[kk][1] != "." } & VALID_IF[k]).size == 2}[0] if !change
        if change
          changed = true
          data[pos.imag][pos.real] = change
        end
      end
    end
    break unless changed
  end
  data
end

def dot_count(data)
  data.sum {|row| row.sum {|v| v == "." ? 1 : 0}}
end

def end_of_circuit(board)
  # pos = nil
  # board.each_with_index do |r, y|
  #   r.each_with_index do |c, x|
  #     pos ||= x + 1*y unless c == "#" || c == "."
  #   end
  # end
  # return nil if pos.nil?
  # loop do
  #   deltas = VALID_IF[c]    
  # end
end

def fill_out_board(data)
  require 'algorithms'
  to_check = Containers::PriorityQueue.new
  to_check.push(data, 0)

  unless to_check.empty?
    board = to_check.pop
    pos = end_of_circuit(board)
    debugger
    return board if pos.nil?
    npos = VALID_IF[board[pos.imag][pos.real]].map {|d| pos + d}.reject{|npos| invalid?(npos, board)}.first
    possible_connections(board, npos) do |conn|
      to_check.add(make_conn(board, conn, npos))
    end
  end
end
require 'debug'
def possible_connections(board, pos)
  val = board[pos.imag][pos.real]
  return [] unless val == "."
  rv = []
  VALID_IF.each do |k, deltas|
    can_connect = deltas.all? do |delta|
      debugger
      npos = pos+delta
      next false if invalid?(npos, board)
      nval = board[npos.imag][npos.real]
      next true if nval == "."
      next false if nval == "#"
      VALID_IF[nval].include?{|nd| nd == -delta }
    end
    rv.push(k) if can_connect
  end
  rv
end

def make_conn(board, conn, pos)
  nboard = board.map{|r|r.dup}
  nboard[npos.imag][npos.real] = conn
  nboard
end

def part1(data)
  make_required_connections(data)
  calculate_board(data)
end

def part2(data)
  make_required_connections(data)
  data = fill_out_board(data)
  calculate_board(data)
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
