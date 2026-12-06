TEST_DATA =<<~DATA.lines.map(&:strip)
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
DATA
REAL_DATA = File.read('day6.txt').lines.map(&:strip)
require 'set'
def parse(data)
  connections = Hash.new { |h, k| h[k] = Set.new }
  data.each do |line|
    w, rest = line.split('-', 2)
    all = rest.split(',')
    all.each do |c|
      connections[w].add(c)
      connections[c].add(w)
    end
  end
  connections
end

def distances(conns, corner)
  visited = {}
  queue = [corner]
  visited[corner] = 0
  while queue.any?
    current = queue.shift
    conns[current].each do |neighbor|
      unless visited.key?(neighbor)
        visited[neighbor] = visited[current] + 1
        queue << neighbor
      end
    end
  end
  visited
end

def corner(conns)
  conns.keys.select {|n| conns[n].size == 2}
end

def part1(data)
  conns = parse(data)
  corners = corner(conns)
  d = corners.map { |c| distances(conns, c) }
  conns.keys.select {|k| d.all? {|dist| dist[k] == d[0][k]} }
end

def part2(data)
end

puts part1(TEST_DATA)
puts part1(REAL_DATA)
# puts part2(TEST_DATA)
# puts part2(REAL_DATA)
