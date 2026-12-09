package main

import (
	"bufio"
	"fmt"
	"os"
)

var W, H, total int
var wall []bool

type state struct {
	e    []int8
	uf   []int32
	size []int32
}

func (s *state) clone() *state {
	n := &state{make([]int8, len(s.e)), make([]int32, len(s.uf)), make([]int32, len(s.size))}
	copy(n.e, s.e)
	copy(n.uf, s.uf)
	copy(n.size, s.size)
	return n
}
func (s *state) find(x int) int {
	for int(s.uf[x]) != x {
		s.uf[x] = s.uf[s.uf[x]]
		x = int(s.uf[x])
	}
	return x
}

func edgeIdx(i, d int) int {
	r, c := i/W, i%W
	switch d {
	case 0:
		if r == 0 || wall[i-W] {
			return -1
		}
		return 2*(i-W) + 1
	case 1:
		if c == W-1 || wall[i+1] {
			return -1
		}
		return 2 * i
	case 2:
		if r == H-1 || wall[i+W] {
			return -1
		}
		return 2*i + 1
	default:
		if c == 0 || wall[i-1] {
			return -1
		}
		return 2 * (i - 1)
	}
}

func (s *state) set(idx int, v int8, cyc bool) bool {
	if s.e[idx] == v {
		return true
	}
	if s.e[idx] != 0 {
		return false
	}
	s.e[idx] = v
	if v == 1 && cyc {
		a := idx / 2
		b := a + 1
		if idx%2 == 1 {
			b = a + W
		}
		ra, rb := s.find(a), s.find(b)
		if ra == rb {
			if int(s.size[ra]) != total {
				return false
			}
		} else {
			s.uf[ra] = int32(rb)
			s.size[rb] += s.size[ra]
		}
	}
	return true
}

func (s *state) propagate(cyc bool) bool {
	changed := true
	for changed {
		changed = false
		for i := 0; i < W*H; i++ {
			if wall[i] {
				continue
			}
			y, u := 0, 0
			var ed [4]int
			n := 0
			for d := 0; d < 4; d++ {
				x := edgeIdx(i, d)
				if x < 0 {
					continue
				}
				ed[n] = x
				n++
				if s.e[x] == 1 {
					y++
				} else if s.e[x] == 0 {
					u++
				}
			}
			if y > 2 || y+u < 2 {
				return false
			}
			if u > 0 {
				var v int8 = 0
				if y == 2 {
					v = 2
				} else if y+u == 2 {
					v = 1
				}
				if v != 0 {
					for k := 0; k < n; k++ {
						if s.e[ed[k]] == 0 {
							if !s.set(ed[k], v, cyc) {
								return false
							}
						}
					}
					changed = true
				}
			}
		}
		if cyc {
			for idx := 0; idx < len(s.e); idx++ {
				if s.e[idx] != 0 {
					continue
				}
				a := idx / 2
				if wall[a] {
					continue
				}
				b := a + 1
				if idx%2 == 1 {
					b = a + W
				}
				if b >= W*H || wall[b] || edgeIdx(a, map[bool]int{true: 2, false: 1}[idx%2 == 1]) != idx {
					continue
				}
				ra, rb := s.find(a), s.find(b)
				if ra == rb && int(s.size[ra]) != total {
					s.e[idx] = 2
					changed = true
				}
			}
		}
	}
	return true
}

func search(s *state) *state {
	if !s.propagate(true) {
		return nil
	}
	for idx := 0; idx < len(s.e); idx++ {
		if s.e[idx] == 0 {
			a := idx / 2
			if wall[a] {
				continue
			}
			b := a + 1
			if idx%2 == 1 {
				b = a + W
			}
			if b >= W*H || wall[b] || edgeIdx(a, map[bool]int{true: 2, false: 1}[idx%2 == 1]) != idx {
				continue
			}
			c := s.clone()
			if c.set(idx, 1, true) {
				if r := search(c); r != nil {
					return r
				}
			}
			c2 := s.clone()
			if c2.set(idx, 2, true) {
				return search(c2)
			}
			return nil
		}
	}
	// complete
	for i := 0; i < W*H; i++ {
		if !wall[i] {
			if int(s.size[s.find(i)]) != total {
				return nil
			}
			break
		}
	}
	return s
}

func score(s *state) int64 {
	var sum int64
	for i := 0; i < W*H; i++ {
		if wall[i] {
			continue
		}
		var m [4]bool
		cnt := 0
		for d := 0; d < 4; d++ {
			x := edgeIdx(i, d)
			if x >= 0 && s.e[x] == 1 {
				m[d] = true
				cnt++
			}
		}
		if cnt != 2 {
			continue
		}
		var b int64
		switch {
		case m[0] && m[2]:
			b = 2
		case m[1] && m[3]:
			b = 3
		case m[2] && m[1]:
			b = 5
		case m[2] && m[3]:
			b = 7
		case m[0] && m[1]:
			b = 11
		default:
			b = 13
		}
		r, c := int64(i/W), int64(i%W)
		sum += b * (1 + r + 1000*c)
	}
	return sum
}

func main() {
	sc := bufio.NewScanner(os.Stdin)
	sc.Buffer(make([]byte, 1<<20), 1<<26)
	var g []string
	for sc.Scan() {
		t := sc.Text()
		if len(t) > 0 {
			g = append(g, t)
		}
	}
	H = len(g)
	W = len(g[0])
	wall = make([]bool, W*H)
	for r := 0; r < H; r++ {
		for c := 0; c < W; c++ {
			if g[r][c] == '#' {
				wall[r*W+c] = true
			} else {
				total++
			}
		}
	}
	dirs := map[byte][4]bool{
		'|': {true, false, true, false},
		'-': {false, true, false, true},
		'F': {false, true, true, false},
		'7': {false, false, true, true},
		'L': {true, true, false, false},
		'J': {true, false, false, true},
	}
	mk := func(cyc bool) *state {
		s := &state{make([]int8, 2*W*H), make([]int32, W*H), make([]int32, W*H)}
		for i := range s.uf {
			s.uf[i] = int32(i)
			s.size[i] = 1
		}
		for i := 0; i < W*H; i++ {
			if wall[i] {
				continue
			}
			dd, ok := dirs[g[i/W][i%W]]
			if !ok {
				continue
			}
			for d := 0; d < 4; d++ {
				x := edgeIdx(i, d)
				if x < 0 {
					continue
				}
				if dd[d] {
					s.set(x, 1, cyc)
				} else {
					if s.e[x] == 0 {
						s.e[x] = 2
					}
				}
			}
		}
		return s
	}
	s1 := mk(false)
	s1.propagate(false)
	fmt.Println(score(s1))
	s2 := search(mk(true))
	if s2 == nil {
		fmt.Println("-")
		return
	}
	fmt.Println(score(s2))
}
