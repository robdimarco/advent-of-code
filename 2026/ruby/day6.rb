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
  center(conns)
end

def center(conns)
  corners = corner(conns)
  d = corners.map { |c| distances(conns, c) }
  conns.keys.select {|k| d.all? {|dist| dist[k] == d[0][k]} }
end

def part2(data, coords, target)
  conns = parse(data)
  corners = corner(conns)
  d_map = Hash.new { |h, k| h[k] = distances(conns, k) }
  
  c0 = corners[0]
  _, c1, _, _ = corners.sort_by{|c| d_map[c0][c] || 0}

  rel_coords = {c0 => 0}
  to_check = [c0]
  while to_check.any? do
    origin = to_check.shift
    pos = rel_coords[origin]
    d = d_map[c1][origin]
    conns[origin].each do |dest|
      next if rel_coords.key?(dest)
      rel_coords[dest] = pos + (d_map[c1][dest] < d ? 1i : 1)
      to_check.push(dest)
    end
  end
  p1, p2 = coords.keys
  r = rotation(rel_coords[p1], coords[p1], rel_coords[p2], coords[p2])
  t = transform(rel_coords[p1], coords[p1], rel_coords[target], r)
  "#{t.real},#{t.imag}"
end

def rotation(old_1, new_1, old_2, new_2)
  move_1 = old_2 - old_1
  move_2 = new_2 - new_1
  invert = false
  if move_1.real.abs != move_2.real.abs
    move_1 = move_1.imag + 1i*move_1.real
    invert = true
  end
  [(move_2.real/move_1.real) + 1i*(move_2.imag/move_1.imag), invert]
end

def transform(old_1, new_1, old_2, r)
  move = old_2 - old_1
  ratio, invert = r
  move = move.imag + 1i*move.real if invert
  move.real * ratio.real + 1i * move.imag * ratio.imag + new_1
end



puts part1(TEST_DATA)
puts part1(REAL_DATA)
puts part2(TEST_DATA, {"1" => 11 + 20i, "2" => 10 + 22i, "3" => 12 + 20i}, "7")
puts part2(REAL_DATA, {"1" => 47 + 30i, "2" => 29 + 59i, "3" => 56 + 35i}, "2026")
