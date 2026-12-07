package main

import (
	"bufio"
	"fmt"
	"math/big"
	"os"
	"strconv"
	"strings"
)

type row struct {
	c map[int]*big.Rat
	k [2]*big.Rat
}

var ids = map[string]int{}

func id(s string) int {
	if v, ok := ids[s]; ok {
		return v
	}
	ids[s] = len(ids)
	return ids[s]
}

func newRow() *row {
	return &row{c: map[int]*big.Rat{}, k: [2]*big.Rat{new(big.Rat), new(big.Rat)}}
}

func (r *row) add(v int, x int64) {
	if e, ok := r.c[v]; ok {
		e.Add(e, big.NewRat(x, 1))
		if e.Sign() == 0 {
			delete(r.c, v)
		}
	} else if x != 0 {
		r.c[v] = big.NewRat(x, 1)
	}
}

var pivots = map[int]*row{}

func reduce(r *row) {
	for {
		found := -1
		for v := range r.c {
			if _, ok := pivots[v]; ok {
				found = v
				break
			}
		}
		if found < 0 {
			return
		}
		p := pivots[found]
		c := new(big.Rat).Set(r.c[found])
		for v, pc := range p.c {
			t := new(big.Rat).Mul(c, pc)
			if e, ok := r.c[v]; ok {
				e.Sub(e, t)
				if e.Sign() == 0 {
					delete(r.c, v)
				}
			} else {
				r.c[v] = t.Neg(t)
			}
		}
		for i := 0; i < 2; i++ {
			t := new(big.Rat).Mul(c, p.k[i])
			r.k[i].Sub(r.k[i], t)
		}
	}
}

func insert(r *row) {
	reduce(r)
	if len(r.c) == 0 {
		return
	}
	var pv int
	for v := range r.c {
		pv = v
		break
	}
	inv := new(big.Rat).Inv(r.c[pv])
	for _, c := range r.c {
		c.Mul(c, inv)
	}
	r.k[0].Mul(r.k[0], inv)
	r.k[1].Mul(r.k[1], inv)
	pivots[pv] = r
}

func pair(s string) (int64, int64) {
	p := strings.Split(s, ",")
	x, _ := strconv.ParseInt(p[0], 10, 64)
	y, _ := strconv.ParseInt(p[1], 10, 64)
	return x, y
}

func fm(r *big.Rat) string {
	if r.IsInt() {
		return r.Num().String()
	}
	return r.FloatString(3)
}

func query(name string) string {
	v, ok := ids[name]
	if !ok {
		return "?"
	}
	r := newRow()
	r.c[v] = big.NewRat(1, 1)
	reduce(r)
	if len(r.c) != 0 {
		return "?"
	}
	x := new(big.Rat).Neg(r.k[0])
	y := new(big.Rat).Neg(r.k[1])
	return fm(x) + "," + fm(y)
}

func main() {
	sc := bufio.NewScanner(os.Stdin)
	sc.Buffer(make([]byte, 1<<20), 1<<26)
	for sc.Scan() {
		w := strings.Fields(sc.Text())
		if len(w) < 4 || w[1] != "is" {
			continue
		}
		switch {
		case w[2] == "at":
			x, y := pair(w[3])
			r := newRow()
			r.add(id(w[0]), 1)
			r.k[0].SetInt64(x)
			r.k[1].SetInt64(y)
			insert(r)
		case w[2] == "between" && len(w) >= 6:
			r := newRow()
			n, a, b := id(w[0]), id(w[3]), id(w[5])
			r.add(n, 2)
			r.add(a, -1)
			r.add(b, -1)
			insert(r)
		case len(w) >= 5 && w[3] == "from":
			x, y := pair(w[2])
			r := newRow()
			n, a := id(w[0]), id(w[4])
			r.add(n, 1)
			r.add(a, -1)
			r.k[0].SetInt64(x)
			r.k[1].SetInt64(y)
			insert(r)
		}
	}
	fmt.Println(query("SHOVEL"))
	fmt.Println(query("X"))
}
