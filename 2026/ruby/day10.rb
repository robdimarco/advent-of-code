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

DIRS=[1, 1i, -1, -1i]
Grid = Struct.new(:data) do
  def val(pos)
    data[pos.imag][pos.real]
  end
  def valid?(pos)
    pos.imag >= 0 && pos.imag < data.size && pos.real >=0 && pos.real < data[pos.imag].size && val(pos) != "#"
  end
  def dump(all_pos)
    rv = ""
    data.each_with_index do |row, y|
      row.each_with_index do |v, x|
        rv += if all_pos.include?(x + 1i*y)
          "@"
        elsif v == "@"
          "."
        else
          v
        end
      end
      rv += "\n"      
    end
    rv
  end
  def targets
    return @targets if @targets
    targets = []
    data.each_with_index do |row, y|
      row.each_with_index do |v, x|
        targets.push(x + 1i*y) if v == "S"
      end
    end
    @targets = targets.sort_by(&:real)
  end

  def matches(all_pos)
    all_pos.select{|pos| targets.include?(pos)}
  end

  def target(pos)
    targets.detect {|t| t.real >= pos.real}    
  end

  def score(all_pos)
    all_pos.sum do |pos|
      t = target(pos)
      t.real - pos.real + t.imag - pos.imag
    end
  end

  def mindist(all_pos)
    all_pos.map do |pos|
      targets.map {|t| (t.real - pos.real).abs + (t.imag - pos.imag).abs}.min
    end.max
  end
end

require 'debug'
def path(grid, start)
  visited = {start => 0}
  to_check = [[start,0]]
  until to_check.empty? do
    pos, dist = to_check.shift
    DIRS.each do |d|
      npos = pos + d
      ndist = dist + 1
      next if visited[npos] && visited[npos] <= ndist

      visited[npos] = ndist
      if grid.valid?(npos)
        to_check.push([npos, ndist])
      end
    end
  end
  visited
end

require "algorithms"
def multipath(grid, starts)
  mindists = {}
  grid.targets.each {|t| mindists.merge!(path(grid, t)) {|_, a, b| [a, b].min}}

  visited = {starts => 0}
  to_check = Containers::PriorityQueue.new
  to_check.push([starts,0], 0)
  moves = -1
  until to_check.empty? do
    all_pos, dist = to_check.pop
    min_dist = all_pos.map{|pos| if mindists[pos].nil?; debugger; end; mindists[pos]}.max
    # debugger if moves > -1 && dist + grid.score(all_pos) >= moves && dist < moves
    next if moves > -1 && dist + min_dist >= moves
    # puts "\n#{to_check.size} #{moves} #{dist} #{visited.size} #{grid.score(all_pos)} \n#{grid.dump(all_pos)}" if rand(5000)== 0
    DIRS.each do |d|
      nposes = all_pos.map {|pos| npos = pos + d; grid.valid?(npos) ? npos : pos}
      debugger unless nposes.all?{|npos| mindists[npos]}
      ndist = dist + 1
      next if visited[nposes] && visited[nposes] <= ndist

      visited[nposes] = ndist
      if nposes.map{|npos| grid.val(npos)}.uniq == ["S"]
        moves = moves == -1 ? ndist : [moves, ndist].min
        next
      end
      to_check.push([nposes, ndist], [ -ndist - nposes.map{|pos| mindists[pos]}.max, -ndist])
      # to_check.push([nposes, ndist], [grid.matches(nposes), -visited.size])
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

def robots(grid)
  starts = []
  grid.data.each_with_index do |r, y|
    r.each_with_index do |v, x|
      starts.push(x + 1i) if v == "@"
    end
  end
  starts
end

def part1(data)
  grids = parse(data)
  vals = grids.map do |grid|
    robots(grid).map {|s| vals = path(grid, s); vals[grid.target(s)]}.sum
  end
  vals.reduce(&:*)
end

def part2(data)
  grids = parse(data)
  vals = grids.map do |grid|
    multipath(grid, robots(grid))
  end
  vals.reduce(&:*)
end

unless ARGV.include?("2")
  v = part1(TEST_DATA)
  raise "Part 1: Expected TEST_DATA to equal 48384 but equaled #{v}" unless v == 48384

  puts "Part 1 #{part1(REAL_DATA)}"
end

unless ARGV.include?("1")
  v = part2(TEST_DATA)
  raise "Part 2: Expected TEST_DATA to equal 11424 but equaled #{v}" unless v == 11424
  puts "Real"
  puts "Part 2 #{part2(REAL_DATA)}"
end
