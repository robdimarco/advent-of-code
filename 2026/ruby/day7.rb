TEST_DATA =<<~DATA.lines.map(&:strip)
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
DATA
REAL_DATA = File.read('day7.txt').lines.map(&:strip)

def parse(data)
  data.map do |line|
    if line =~ /^([A-Z]+) is at (\d+),(\d+)$/
      a, b, c = [$1, $2, $3]
      [->(positions){ positions[a] = b.to_i + (1i * c.to_i)}, []]
    elsif line =~ /^([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)$/
      a, b, c, d = [$1, $2, $3, $4]
      [->(positions){ positions[a] = positions[d] + b.to_i + (1i * c.to_i)}, [d]]
    elsif line =~ /^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$/
      a, b, c = [$1, $2, $3]
      [->(positions){
        p_1 = positions[b]
        p_2 = positions[c]
        positions[a] = (p_1 + p_2) /2
      }, [b, c]]
    else 
      raise "doh... #{line}"
    end
  end
end

def part1(data)
  positions = {}
  rules = parse(data)
  while rules.any?
    rule = rules.shift
    if rule[1].all? {|n| positions.key?(n)}
      rule[0].call(positions)
      return positions['SHOVEL'] if positions.key?('SHOVEL')
    else
      rules.push(rule)
      next
    end
  end
  raise "doh..."
end

def part2(data)
end



puts part1(TEST_DATA).inspect
puts part1(REAL_DATA).inspect
# puts part2(TEST_DATA)
# puts part2(REAL_DATA)
