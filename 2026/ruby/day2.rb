REAL_DATA = File.read('day2.txt').lines.map(&:strip)[0]

EXAMPLE="roygbv"

def distance(pos, npos)
  if npos > pos
    npos - pos
  else
    EXAMPLE.length - pos + npos
  end
end

def part1(data)
  chars = data.chars
  pos = 0
  steps = 0

  while chars.any? do
    c = chars.shift
    npos = EXAMPLE.index(c)
    steps += distance(pos, npos)
    pos = npos
    # puts "c: #{c}, npos: #{npos}, pos: #{pos}, steps: #{steps}"
  end
  steps
end

def part2(data)
  chars = data.chars
  pos = 0
  steps = 0

  while chars.any? do
    uchars = chars.uniq
    uc = uchars.max_by {|c| distance(pos, EXAMPLE.index(c))}
    steps += distance(pos, EXAMPLE.index(uc))
    pos = EXAMPLE.index(uc)
    rejected = false
    chars = chars.reject {|c| if !rejected && c == uc; rejected = true; end  }
  end

  steps
end

# puts part1("obbvb") == 16
# puts part1("roygbv") == 11
# puts part1("vbgyor") == 30
# puts part1("vvvvvv") == 35
# puts part1(REAL_DATA)

puts part2("rybryb") == 32
puts part2("vrvbvg") == 33
puts part2("groovyyoyo") == 55
puts part2("roygbvroygbvroygbv") == 103
puts part2(REAL_DATA)