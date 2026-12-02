REAL_DATA = File.read('day2.txt').lines.map(&:strip)[0]

EXAMPLE="roygbv"

def part1(data)
  chars = data.chars
  pos = 0
  steps = 0

  while chars.any? do
    c = chars.shift
    npos = EXAMPLE.index(c)
    if npos > pos
      steps += npos - pos
      pos = npos
    else
      steps += EXAMPLE.length - pos + npos
      pos = npos
    end
    # puts "c: #{c}, npos: #{npos}, pos: #{pos}, steps: #{steps}"
  end
  steps
end

def part2(data)
end

puts part1("obbvb") == 16
puts part1("roygbv") == 11
puts part1("vbgyor") == 30
puts part1("vvvvvv") == 35
puts part1(REAL_DATA)
