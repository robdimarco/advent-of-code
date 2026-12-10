TEST_DATA =<<~DATA.lines.map(&:strip).map(&:chars)
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
DATA

REAL_DATA = File.read('day10.txt').lines.map(&:strip).map(&:chars)

DIRS=[1, -1, 1i, -1i]
Grid = Struct.new(:data) do
  def val(pos)
    data[pos.imag][pos.real]
  end
  def valid?(pos)
    pos.imag >= 0 && pos.imag < data.size && pos.real >=0 && pos.real < data[pos.imag].size && val(pos) != "#"
  end
end

def path(grid, start)
  visited = {start => 0}
  to_check = [[start,0]]
  moves = -1
  until to_check.empty? do
    pos, dist = to_check.shift
    DIRS.each do |d|
      npos = pos + d
      ndist = dist + 1
      next if visited[npos] && visited[npos] <= ndist

      visited[npos] = ndist
      if grid.val(npos) == "S"
        moves = moves == -1 ? ndist : [moves, ndist].min
        next
      end
      if grid.valid?(npos)
        to_check.push([npos, ndist])
      end
    end
  end
  moves
end

def parse(data)
  g = []
  rv = [g]
  data.each do |line|
    if line.size == 0
      g = []
      rv.push(g)
    else
      g.push(line)
    end
  end
  rv.map {|n| Grid.new(n)}
end

def part1(data)
  grids = parse(data)
  vals = grids.map do |grid|
    starts = []
    grid.data.each_with_index do |r, y|
      r.each_with_index do |v, x|
        starts.push(x + 1i) if v == "@"
      end
    end
    starts.map {|s| path(grid, s)}.sum
  end
  vals.reduce(&:*)
end

def part2(data)
end

unless ARGV.include?("2")
  v = part1(TEST_DATA)
  raise "Part 1: Expected TEST_DATA to equal 48384 but equaled #{v}" unless v == 48384

  puts "Part 1 #{part1(REAL_DATA)}"
end

unless ARGV.include?("1")
  v = part2(TEST_DATA)
  raise "Part 2: Expected TEST_DATA to equal X but equaled #{v}" unless v == X
  puts "Part 2 #{part2(REAL_DATA)}"
end
