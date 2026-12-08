TEST_DATA =<<~DATA.lines.map(&:strip)
Seed: abcde
Password start: 60
Password length: 8
DATA
REAL_DATA = File.read('day8.txt').lines.map(&:strip)

# def letter(seed: str, p: int) -> str:
#     """Get letter."""
#     while p >= len(seed):
#         q = p - len(seed)
#         k = (math.isqrt(8 * q + 1) - 1) // 2
#         p = 2 * k - (q - k * (k + 1) // 2)
#     return seed[p]
def letter(seed, pos)
  while pos >= seed.size do
    q = pos - seed.size # distance to get to the position we want
    k = (((8*q+1)**0.5).floor - 1) / 2 # q <= k*(k+1)/2 => 0 <= k^2 + k - 2q, (-1 +/- sqrt(1 + 8q))/2
    pos = 2 * k - (q - (k * (k + 1)/2))
    # puts "q: #{q} k: #{k} pos: #{pos}"
  end
  seed[pos]
end

def algo(seed, start, length)
  (0...length).map do |n|
    letter(seed, start+n)
  end.join
  # loop do
  #   rv += rv[(n-1)...(n+n-1)].reverse
  #   break if rv.length > start + length
  #   n += 1
  # end
  # require 'debug'
  # debugger
end

def part1(data)
  seed = data[0].split(": ")[1]
  start = data[1].split(": ")[1].to_i
  length = data[2].split(": ")[1].to_i
  algo(seed, start - 1, length)
end

def part2(data)
  seed = data[0].split(": ")[1]
  start = data[1].split(": ")[1].to_i
  length = data[2].split(": ")[1].to_i
  start += 100000000000000

  algo(seed, start - 1, length)
end



puts part1(TEST_DATA).inspect
puts part1(REAL_DATA).inspect
puts part2(TEST_DATA)
puts part2(REAL_DATA)
