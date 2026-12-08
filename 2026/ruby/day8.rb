TEST_DATA =<<~DATA.lines.map(&:strip)
Seed: abcde
Password start: 60
Password length: 8
DATA
REAL_DATA = File.read('day8.txt').lines.map(&:strip)
# 1->1  0
# 2->3  1,2
# 3->6  3,4,5
# 4->10 6,7,8,9
def letter(seed, pos)
  while pos >= seed.size do
    # position in the added characters we are interested in
    q = pos - seed.size                
    # For each kth addition of characters, the total added string has a length of k(k+1)/2
    # So if we are at position q, we can figure out what is the k-th value that added the string here.
    # We know that q is somewhere between position (k-1)*k/2 <= q < (k+1)*k/2 (e.g. at pos 0, k == 1, at pos 1,2, k == 2)
    #   Why floor... we know (8*q+1)**0.5).floor must be a integer, 
    #   and subbing in the range of k we can see the floor of that always reduces down to k
    # Now, we have to track back to the previous position. We start from 2k and work backwards the number of characters from the start
    # So, the previous position is in a range of 2k numbers, and we need to subtract back based on our offset

  
    k = (((8*q+1)**0.5).floor - 1) / 2
    pos = 2 * k - (q - (k * (k + 1)/2))
  end
  seed[pos]
end

def algo(seed, start, length)
  (0...length).map do |n|
    letter(seed, start+n)
  end.join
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
