TEST_DATA =<<~DATA.lines.map(&:strip)
acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359
DATA


# [2026]
# acc = acc + -359
# [2385]      
# acc = 4769 - acc if acc < 2385
# [2384..2385] 
# acc = acc + -1 if acc < 2384
# [2384..2385]
# acc = 4765 - acc if acc < 2382
# [2380..2381,2384..2385]
# acc = acc + 1 if acc > 2380
# acc = 4773 - acc if acc > 2385
# acc = 3937 - acc
# acc = acc + -8 if acc > 1554
# acc = acc + 513
# acc = 2109 - acc if acc > 1055
# acc = 1538 - acc
# acc = acc + 48 if acc < 460

REAL_DATA = File.read('day11.txt').lines.map(&:strip)

def accumulate(data, acc)
  eval("acc = #{acc}\n#{data.join("\n")}")
end

def ranges_for_condition(range, op, x)
  if op == ">"
    return {in: range} if range.min > x
    return {out: range} if range.max < x
    {in: Range.new(*[x + 1, range.max].sort), out: Range.new(*[range.min, x].sort)}
  else
    return {in: range} if range.max < x
    return {out: range} if range.min > x
    {in: Range.new(*[x - 1, range.min].sort), out: Range.new(*[x, range.max].sort)}
  end
end

def split_from_if(cmds, range)
  # logic... 
  #   Calculate value to get entries
  #   Find part of calculated values that would meet the if
  #   Find part of original values that would NOT meet the if
  
  nrange = reverse_val(cmds[2..4], range)
  op, x = cmds[-2], cmds[-1].to_i
  # debugger
  [
    ranges_for_condition(nrange, op, x)[:in],
    ranges_for_condition(range, op, x)[:out]
  ].compact
end

def reverse_val(cmds, range)
  first, op, second, _ = cmds
  op = op.to_sym

  rv =
    if cmds[0] == "acc"
      v = second.to_i
      op = op == :+ ? :- : :+
      min = range.min.send(op, v)
      max = range.max.send(op, v)
      min, max = [min, max].sort
      (min..max)
    else
      f = first.to_i
      min = f.send(op, range.min.to_i)
      max = f.send(op, range.max.to_i)
      min, max = [min, max].sort
      (min..max)
    end

  # puts "Running #{run_cmd} -> #{rv} from #{cmds}"
  rv
end
def merge(ranges)
  # debugger if ranges[0].min ==2379
  sranges = ranges.sort_by(&:min)
  rv = [sranges.shift]
  until sranges.empty?
    lr = rv[-1]
    n = sranges.shift
    if lr.overlap?(n) || lr.max == n.min - 1
      rv[-1] = lr.min..n.max
    else
      rv.push(n)
    end
  end
  rv
end

def all_ranges_from_eval(all_ranges, line)
  cmds = line.split(" ")
  raise "Invalid cmd #{line}" unless cmds[0..1] == %w(acc =)
  if cmds.include?("if")
    big = all_ranges.map do |r|
      split_from_if(cmds, r)
    end.compact
    rv = merge(big.flatten.uniq)
  else
    rv = all_ranges.map {|r| reverse_val(cmds[2..-1], r)}
    rv
  end
end

require 'debug'
def find_vals(data, ranges) 
  all_ranges = [ranges]
  data.reverse.each_with_index do |line, idx|
    all_ranges = all_ranges_from_eval(all_ranges, line)
  end
  all_ranges.sum(&:size)
end

def part1(data)
  accumulate(data, 2026)
end

def part2(data)
  find_vals(data, 2026..2026)
end

unless ARGV.include?("2")
  v = part1(TEST_DATA)
  raise "Part 1: Expected TEST_DATA to equal 3545 but equaled #{v}" unless v == 3545

  puts "Part 1 #{part1(REAL_DATA)}"
end

unless ARGV.include?("1")
  v = part2(TEST_DATA)

  raise "Part 2: Expected TEST_DATA to equal 40 but equaled #{v}" unless v == 40
  puts "Real"
  puts "Part 2 #{part2(REAL_DATA)}"
end
