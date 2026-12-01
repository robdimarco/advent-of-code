TEST_DATA =<<~DATA.lines.map(&:strip)
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
DATA
REAL_DATA = File.read('day1.txt').lines.map(&:strip)


def part1(data)
  v = data.map(&:to_i).group_by(&:itself)
  (v.keys.sort_by{|k| -v[k].size }[0..2]).reduce(&:*)
end

def part2(data)
  v = data.map(&:to_i).group_by(&:itself)
  (v.keys.sort_by{|k| v[k].size }[0..2]).reduce(&:*)
end

puts part1(TEST_DATA)
puts part1(REAL_DATA)
puts part2(TEST_DATA)
puts part2(REAL_DATA)