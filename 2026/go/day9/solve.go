package main

// Part 2: each cell holds the set of pieces it could still be (a 6-bit mask
// over pipeKeys). We alternate
//   1. force:  drop pieces that can't agree with some neighbour
//   2. inner loops: drop pieces that would close a loop before the board is full
// until nothing changes, and only guess (with a backtracking stack) when stuck.

import (
	"fmt"
	"math/bits"
	"time"
)

const allPieces = uint8(1<<6 - 1)

var pieceDirs [6]int
var connectsTo [64][9]bool    // some piece in mask connects in direction d
var notConnectsTo [64][9]bool // some piece in mask does NOT connect in direction d
var pieceFor [16]int          // direction pair mask -> piece index

func init() {
	for i, k := range pipeKeys {
		pieceDirs[i] = pipeMask[k]
		pieceFor[pipeMask[k]] = i
	}
	for m := 0; m < 64; m++ {
		for _, d := range moves {
			for i := 0; i < 6; i++ {
				if m&(1<<i) == 0 {
					continue
				}
				if pieceDirs[i]&d != 0 {
					connectsTo[m][d] = true
				} else {
					notConnectsTo[m][d] = true
				}
			}
		}
	}
}

type grid struct {
	w, h    int
	wall    []bool
	nonWall int
}

func (g *grid) nbr(p, d int) int {
	x, y := p%g.w+dx[d], p/g.w+dy[d]
	if x < 0 || y < 0 || x >= g.w || y >= g.h {
		return -1
	}
	return y*g.w + x
}

func decided(m uint8) bool { return bits.OnesCount8(m) == 1 }

func (g *grid) valid(cells []uint8, p, i int) bool {
	for _, d := range moves {
		n := g.nbr(p, d)
		if pieceDirs[i]&d != 0 {
			if n < 0 || g.wall[n] || !connectsTo[cells[n]][opp(d)] {
				return false
			}
		} else if n >= 0 && !g.wall[n] && !notConnectsTo[cells[n]][opp(d)] {
			return false
		}
	}
	return true
}

// force removes pieces inconsistent with neighbours, spreading from queue.
// Returns false if some cell runs out of options.
func (g *grid) force(cells []uint8, queue []int) bool {
	inQ := make([]bool, len(cells))
	for _, p := range queue {
		inQ[p] = true
	}
	for len(queue) > 0 {
		p := queue[len(queue)-1]
		queue = queue[:len(queue)-1]
		inQ[p] = false
		if g.wall[p] {
			continue
		}
		m := cells[p]
		var nm uint8
		for i := 0; i < 6; i++ {
			if m&(1<<i) != 0 && g.valid(cells, p, i) {
				nm |= 1 << i
			}
		}
		if nm == 0 {
			return false
		}
		if nm != m {
			cells[p] = nm
			for _, d := range moves {
				if n := g.nbr(p, d); n >= 0 && !g.wall[n] && !inQ[n] {
					inQ[n] = true
					queue = append(queue, n)
				}
			}
		}
	}
	return true
}

type loopResult int

const (
	loopOK loopResult = iota
	loopContradiction
	loopSolved
)

// innerLoops walks every fragment of decided cells. A closed fragment is
// either the full solution or a contradiction. If both open ends of a fragment
// point into the same undecided cell, that cell can't take the piece joining
// them (unless doing so would complete the board). Returns cells it changed.
func (g *grid) innerLoops(cells []uint8) (loopResult, []int) {
	undecided := 0
	for p, m := range cells {
		if !g.wall[p] && !decided(m) {
			undecided++
		}
	}
	seen := make([]bool, len(cells))
	var changed []int
	for p, m := range cells {
		if g.wall[p] || seen[p] || !decided(m) {
			continue
		}
		seen[p] = true
		count := 1
		dirs := pieceDirs[bits.TrailingZeros8(m)]
		var endCell [2]int
		var endDir [2]int // direction from end cell back into the fragment
		closed := false
		k := 0
		for _, d0 := range moves {
			if dirs&d0 == 0 {
				continue
			}
			cur, d := p, d0
			for {
				n := g.nbr(cur, d)
				if n == p {
					closed = true
					break
				}
				if !decided(cells[n]) {
					endCell[k], endDir[k] = n, opp(d)
					break
				}
				seen[n] = true
				count++
				d = pieceDirs[bits.TrailingZeros8(cells[n])] &^ opp(d)
				cur = n
			}
			if closed {
				break
			}
			k++
		}
		if closed {
			if undecided == 0 && count == g.nonWall {
				return loopSolved, nil
			}
			return loopContradiction, nil
		}
		x := endCell[0]
		if x != endCell[1] {
			continue
		}
		if undecided == 1 && count == g.nonWall-1 {
			continue // closing here completes the whole loop
		}
		bit := uint8(1) << pieceFor[endDir[0]|endDir[1]]
		if cells[x]&bit != 0 {
			cells[x] &^= bit
			if cells[x] == 0 {
				return loopContradiction, nil
			}
			changed = append(changed, x)
		}
	}
	return loopOK, changed
}

type stats struct {
	rounds, guesses, backtracks, maxDepth int
}

// propagate runs force + innerLoops to a fixpoint.
func (g *grid) propagate(cells []uint8, queue []int, st *stats) (ok, solved bool) {
	for {
		st.rounds++
		if !g.force(cells, queue) {
			return false, false
		}
		res, changed := g.innerLoops(cells)
		switch res {
		case loopContradiction:
			return false, false
		case loopSolved:
			return true, true
		}
		if len(changed) == 0 {
			return true, false
		}
		queue = queue[:0]
		for _, p := range changed {
			queue = append(queue, p)
			for _, d := range moves {
				if n := g.nbr(p, d); n >= 0 && !g.wall[n] {
					queue = append(queue, n)
				}
			}
		}
	}
}

func (g *grid) mostConstrained(cells []uint8) int {
	best, bestN := -1, 7
	for p, m := range cells {
		if g.wall[p] {
			continue
		}
		if n := bits.OnesCount8(m); n > 1 && n < bestN {
			best, bestN = p, n
		}
	}
	return best
}

type frame struct {
	cells   []uint8
	pos     int
	options []int
}

func (g *grid) solve(cells []uint8, st *stats) []uint8 {
	all := make([]int, len(cells))
	for i := range all {
		all[i] = i
	}
	ok, solved := g.propagate(cells, all, st)
	if !ok {
		return nil
	}
	if solved {
		return cells
	}
	und := 0
	for p, m := range cells {
		if !g.wall[p] && !decided(m) {
			und++
		}
	}
	fmt.Printf("  after initial propagation: %d undecided cells\n", und)

	var stack []frame
	for {
		if cells != nil {
			pos := g.mostConstrained(cells)
			var opts []int
			for i := 0; i < 6; i++ {
				if cells[pos]&(1<<i) != 0 {
					opts = append(opts, i)
				}
			}
			stack = append(stack, frame{cells, pos, opts})
			if len(stack) > st.maxDepth {
				st.maxDepth = len(stack)
			}
		}
		cells = nil
		for cells == nil {
			if len(stack) == 0 {
				return nil
			}
			f := &stack[len(stack)-1]
			if len(f.options) == 0 {
				stack = stack[:len(stack)-1]
				st.backtracks++
				continue
			}
			choice := f.options[0]
			f.options = f.options[1:]
			st.guesses++
			trial := append([]uint8(nil), f.cells...)
			trial[f.pos] = 1 << choice
			q := []int{f.pos}
			for _, d := range moves {
				if n := g.nbr(f.pos, d); n >= 0 && !g.wall[n] {
					q = append(q, n)
				}
			}
			ok, solved := g.propagate(trial, q, st)
			if solved {
				return trial
			}
			if ok {
				cells = trial
			}
		}
	}
}

func part2(data Board) int {
	t0 := time.Now()
	g := &grid{w: len(data[0]), h: len(data)}
	g.wall = make([]bool, g.w*g.h)
	cells := make([]uint8, g.w*g.h)
	for y, row := range data {
		for x, c := range row {
			p := y*g.w + x
			switch c {
			case '#':
				g.wall[p] = true
			case '.':
				cells[p] = allPieces
				g.nonWall++
			default:
				cells[p] = 1 << pieceFor[pipeMask[c]]
				g.nonWall++
			}
		}
	}
	st := &stats{}
	res := g.solve(cells, st)
	if res == nil {
		panic("no solution")
	}
	out := make(Board, g.h)
	for y := range out {
		out[y] = make([]byte, g.w)
		for x := range out[y] {
			p := y*g.w + x
			if g.wall[p] {
				out[y][x] = '#'
			} else {
				out[y][x] = pipeKeys[bits.TrailingZeros8(res[p])]
			}
		}
	}
	fmt.Printf("  %dx%d solved in %v: %d propagation rounds, %d guesses, %d backtracks, max depth %d\n",
		g.w, g.h, time.Since(t0), st.rounds, st.guesses, st.backtracks, st.maxDepth)
	return calculateBoard(out)
}
