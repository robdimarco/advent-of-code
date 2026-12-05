TEST_DATA =<<~DATA.lines.map(&:strip)[0]
[9] [*9] [/2] [1->9] [oct] [bksp]
DATA
REAL_DATA = File.read('day5.txt').lines.map(&:strip)[0]

def transform(val)
  if val =~ /^\d$/
    ->(v) {v.to_i == 0 ? val : "#{v}#{val}"}
  elsif val =~ /\*(\d)/
    n = $1
    ->(v) {v.to_i * n.to_i }
  elsif val =~ /\/(\d)/
    n = $1
    ->(v) {v.to_i / n.to_i}
  elsif val =~ /(\d)\-\>(\d)/
    n = $1
    m = $2
    ->(v) {v.to_s.gsub(n, m)}
  elsif val == 'oct'
    ->(v) {v.to_i.to_s(8)}
  elsif val == 'bksp'
    ->(v) {v.size <=1 ? "0" : v.to_s[0..-2]}
  else
    raise 'doh'
  end
end

require 'set'
def part1(data)
  instructions = data.scan(/\[[^\]]+\]/).map{|s|s.delete('[]')}.map{|instr| transform(instr)}
  vals = Hash.new{|h,k| h[k] = Set.new}
  vals[0] = Set.new(["0"])
  3.times do |i|
    vals[i].each do |starting|
      instructions.each do |instr|
        vals[i+1].add(instr.call(starting))
      end
    end
  end
  vals.values.map{|s| s.map(&:to_i)}.flatten.uniq.sort
end

def part2(data)
  instructions = data.scan(/\[[^\]]+\]/).map{|s|s.delete('[]')}.map{|instr| transform(instr)}
  todo = ["0"]
  vals = Set.new
  vals.add(0)
  while todo.any?
    n = todo.shift
    instructions.each do |instr|
      new_val = instr.call(n.to_s).to_i
      next if new_val >= 10_000
      next if vals.include?(new_val)
      vals.add(new_val)
      todo << new_val
    end
  end
  vals.to_a.sort
end
# puts transform("9").call("0")
# puts transform("*9").call("0")
# puts transform("*9").call("9")

# puts ["[9]", "[*9]", "[bksp]"].map{|n| transform(n.delete('[]'))}.reduce("0") {|acc, instr| instr.call(acc)}.inspect

puts part1(TEST_DATA).sum
puts part1(REAL_DATA).sum
puts part2(TEST_DATA).sum
puts part2(REAL_DATA).sum
