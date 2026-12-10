// Port of ../ruby/day9.rb. Part 1 is the original forcing; part 2 is in solve.go.
package main

import (
	"fmt"
	"os"
	"strings"
)

type Board [][]byte

func parse(s string) Board {
	var b Board
	for _, l := range strings.Split(s, "\n") {
		l = strings.TrimSpace(l)
		b = append(b, []byte(l))
	}
	// Ruby's heredoc .lines does not produce a trailing empty line
	if len(b) > 0 && len(b[len(b)-1]) == 0 {
		b = b[:len(b)-1]
	}
	return b
}

const simpleData = `...
.#.
...
`

const mediumData = `...#..
......
F...F.
L..7..
......
...#..
`

const testData = `..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
`

func calculateBoard(data Board) int {
	rv := 0
	for y, row := range data {
		for x, val := range row {
			var base int
			switch val {
			case '|':
				base = 2
			case '-':
				base = 3
			case 'F':
				base = 5
			case '7':
				base = 7
			case 'L':
				base = 11
			case 'J':
				base = 13
			case '.', '#':
				base = 0
			default:
				panic(fmt.Sprintf("unknown symbole %c", val))
			}
			rv += base * (1 + y + 1000*x)
		}
	}
	return rv
}

// Directions as bits; MOVES order in Ruby is [1, -1, 1i, -1i] = R, L, D, U.
const (
	R = 1
	L = 2
	D = 4
	U = 8
)

var moves = [4]int{R, L, D, U}
var dx = [9]int{R: 1, L: -1, D: 0, U: 0}
var dy = [9]int{R: 0, L: 0, D: 1, U: -1}

func opp(d int) int {
	switch d {
	case R:
		return L
	case L:
		return R
	case D:
		return U
	}
	return D
}

// VALID_MOVES, in Ruby key order with each value's delta order preserved.
var pipeKeys = []byte{'|', '-', 'F', '7', 'L', 'J'}
var pipeDeltas = map[byte][2]int{
	'|': {U, D},
	'-': {L, R},
	'F': {D, R},
	'7': {D, L},
	'L': {R, U},
	'J': {L, U},
}
var pipeMask [256]int
var pipeDeltaArr [256][2]int

func init() {
	for k, ds := range pipeDeltas {
		pipeMask[k] = ds[0] | ds[1]
		pipeDeltaArr[k] = ds
	}
}

func popcount(m int) int {
	c := 0
	for ; m != 0; m &= m - 1 {
		c++
	}
	return c
}

func invalid(data Board, x, y int) bool {
	return y < 0 || y >= len(data) || x < 0 || x >= len(data[y])
}

func moveFromDeltas(mask int) byte {
	for _, k := range pipeKeys {
		if popcount(pipeMask[k]&mask) == 2 {
			return k
		}
	}
	return 0 // nil in Ruby
}

func transitions(data Board, x, y int, allowToDot bool) []byte {
	if data[y][x] != '.' {
		return nil
	}
	must, blocked := 0, 0
	for _, d := range moves {
		nx, ny := x+dx[d], y+dy[d]
		if invalid(data, nx, ny) || data[ny][nx] == '#' {
			blocked |= d
		} else if pm := pipeMask[data[ny][nx]]; pm != 0 {
			if pm&opp(d) != 0 {
				must |= d
			} else {
				blocked |= d
			}
		}
	}
	if popcount(must) == 2 {
		return []byte{moveFromDeltas(must)}
	}
	mv := (R | L | D | U) &^ blocked
	if popcount(mv) == 2 {
		return []byte{moveFromDeltas(mv)}
	}
	if !allowToDot {
		return nil
	}
	var rv []byte
	for _, k := range pipeKeys {
		pm := pipeMask[k]
		if pm&blocked == 0 && (must == 0 || pm&must == must) {
			rv = append(rv, k)
		}
	}
	return rv
}

func forceBoard(data Board) Board {
	for {
		changed := false
		for y, r := range data {
			for x := range r {
				t := transitions(data, x, y, false)
				if len(t) == 1 {
					changed = true
					data[y][x] = t[0]
				}
			}
		}
		if !changed {
			break
		}
	}
	return data
}

func part1(data Board) int {
	data = forceBoard(data)
	return calculateBoard(data)
}

func boardString(b Board) string {
	rows := make([]string, len(b))
	for i, r := range b {
		rows[i] = string(r)
	}
	return strings.Join(rows, "\n")
}

func main() {
	argv := map[string]bool{}
	for _, a := range os.Args[1:] {
		argv[a] = true
	}
	raw, err := os.ReadFile("day9.txt")
	if err != nil {
		panic(err)
	}
	realData := string(raw)

	if !argv["2"] {
		if v := part1(parse(simpleData)); v != 50104 {
			panic(fmt.Sprintf("Part 1: Expected SIMPLE_DATA to equal 50104 but equaled %d", v))
		}
		if v := part1(parse(mediumData)); v != 290521 {
			panic(fmt.Sprintf("Part 1: Expected MEDIUM_DATA to equal 290521 but equaled %d", v))
		}
		if v := part1(parse(testData)); v != 1853455 {
			panic(fmt.Sprintf("Part 1: Expected TEST_DATA to equal 1853455 but equaled %d", v))
		}
		fmt.Printf("Part 1 %d\n", part1(parse(realData)))
	}

	if !argv["1"] {
		if v := part2(parse(mediumData)); v != 662985 {
			panic(fmt.Sprintf("Part 2: Expected MEDIUM_DATA to equal 662985 but equaled %d", v))
		}
		if v := part2(parse(testData)); v != 2663193 {
			panic(fmt.Sprintf("Part 2: Expected TEST_DATA to equal 2663193 but equaled %d", v))
		}
		fmt.Printf("Part 2 %d\n", part2(parse(realData)))
	}
}
