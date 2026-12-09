SIMPLE_DATA =<<~DATA.lines.map(&:strip).map(&:chars)
...
.#.
...
DATA
TEST_DATA =<<~DATA.lines.map(&:strip).map(&:chars)
..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
DATA

REAL_DATA = File.read('day9.txt').lines.map(&:strip).map(&:chars)

def calculate_board(data)
  rv = 0
  data.each_with_index do |row, y|
    row.each_with_index do |val, x|
      base = case val
        when "|" then 2
        when "-" then 3
        when "F" then 5
        when "7" then 7
        when "L" then 11
        when "J" then 13
        when ".", "#" then 0
        else
          raise "unknown symbole #{val}"
        end
      factor = (1 + y + 1000*x)
      rv += base * factor
    end
  end
  rv
end
VALID_IF = {
  "|" => [-1i, 1i],
  "-" => [-1,  1],
  "F" => [1i,  1],
  "7" => [1i, -1],
  "L" => [1,  -1i],
  "J" => [-1, -1i],
}

def invalid?(npos, data)
  npos.real < 0 || npos.imag < 0 || npos.real >= data[0].size || npos.imag >= data.size 
end

def part1(data)
  to_check = []
  data.size.times do |y|
    data[y].size.times do |x|
      to_check.push(x + 1i * y)
    end
  end

  loop do 
    changed = false
    data.size.times do |y|
      data[y].size.times do |x|
        pos = x + 1i*y
        next unless data[pos.imag][pos.real] == "."
        # puts "Checking #{pos}"
        connectors = {}
        [1, -1, 1i, -1i].each do |delta|
          npos = pos + delta
          next if invalid?(npos, data)
          nval = data[npos.imag][npos.real]
          connectors[delta] = [npos, nval] if nval != "#" && (nval == "." || VALID_IF[nval].any?{|n| n == -delta})
        end

        # puts "  hit on #{pos} #{connectors}"
        change = VALID_IF.keys.select {|k| connectors.keys.size == 2 && (connectors.keys & VALID_IF[k]).size == 2}[0]
        change = VALID_IF.keys.select {|k| (connectors.keys.select{|kk|connectors[kk][1] != "." } & VALID_IF[k]).size == 2}[0] if !change
        # puts "#{connectors.keys} vs. #{connectors.keys.select{|kk|connectors[kk][1] != "." }}"
        if change
          changed = true
          # puts "  setting #{pos} to #{change} #{connectors.keys}"
          data[pos.imag][pos.real] = change
          [1, -1, 1i, -1i].each do |delta|
            npos = pos + delta
            to_check.push(npos) unless invalid?(npos, data)
          end
          connectors.values.each {|v| to_check.push(v[0])}
        end
      end
    end
    break unless changed
  end
  # puts data.map{|l|l.join}.join("\n")
  # puts
  calculate_board(data)
end

def part2(data)
end

v = part1(SIMPLE_DATA)
raise "Expected SAMPLE_DATA to equal 50104 but equaled #{v}" unless v == 50104

v = part1(TEST_DATA)
raise "Expected TEST_DATA to equal 1853455 but equaled #{v}" unless v == 1853455

puts part1(REAL_DATA).inspect
puts part2(TEST_DATA)
puts part2(REAL_DATA)
