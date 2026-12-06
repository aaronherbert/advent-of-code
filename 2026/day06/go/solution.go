package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

func main() {
	sc := bufio.NewScanner(os.Stdin)
	sc.Buffer(make([]byte, 1<<20), 1<<26)
	idx := map[int]int{}
	var ids []int
	get := func(id int) int {
		if i, ok := idx[id]; ok {
			return i
		}
		idx[id] = len(ids)
		ids = append(ids, id)
		return len(ids) - 1
	}
	edges := map[[2]int]bool{}
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if line == "" {
			continue
		}
		p := strings.SplitN(line, "-", 2)
		a, _ := strconv.Atoi(strings.TrimSpace(p[0]))
		ai := get(a)
		for _, s := range strings.Split(p[1], ",") {
			b, err := strconv.Atoi(strings.TrimSpace(s))
			if err != nil {
				continue
			}
			bi := get(b)
			if ai > bi {
				edges[[2]int{bi, ai}] = true
			} else {
				edges[[2]int{ai, bi}] = true
			}
		}
	}
	n := len(ids)
	adj := make([][]int, n)
	for e := range edges {
		adj[e[0]] = append(adj[e[0]], e[1])
		adj[e[1]] = append(adj[e[1]], e[0])
	}
	w := 0
	for w*w < n {
		w++
	}
	bfs := func(s int) []int {
		d := make([]int, n)
		for i := range d {
			d[i] = -1
		}
		d[s] = 0
		q := []int{s}
		for len(q) > 0 {
			u := q[0]
			q = q[1:]
			for _, v := range adj[u] {
				if d[v] < 0 {
					d[v] = d[u] + 1
					q = append(q, v)
				}
			}
		}
		return d
	}
	A := -1
	for i := 0; i < n; i++ {
		if len(adj[i]) == 2 {
			A = i
			break
		}
	}
	dA := bfs(A)
	B := -1
	for i := 0; i < n; i++ {
		if len(adj[i]) == 2 && dA[i] == w-1 {
			B = i
			break
		}
	}
	dB := bfs(B)
	X := make([]int, n)
	Y := make([]int, n)
	for i := 0; i < n; i++ {
		X[i] = (dA[i] - dB[i] + w - 1) / 2
		Y[i] = dA[i] - X[i]
	}
	mid := (w - 1) / 2
	for i := 0; i < n; i++ {
		if X[i] == mid && Y[i] == mid {
			fmt.Println(ids[i])
			break
		}
	}
	tx := [4][2]int{{}, {47, 30}, {29, 59}, {56, 35}}
	i1, i2, i3, iT := idx[1], idx[2], idx[3], idx[2026]
	for t := 0; t < 8; t++ {
		tr := func(i int) (int, int) {
			u, v := X[i], Y[i]
			if t&1 != 0 {
				u, v = v, u
			}
			if t&2 != 0 {
				u = -u
			}
			if t&4 != 0 {
				v = -v
			}
			return u, v
		}
		u, v := tr(i1)
		dx, dy := tx[1][0]-u, tx[1][1]-v
		u2, v2 := tr(i2)
		u3, v3 := tr(i3)
		if u2+dx == tx[2][0] && v2+dy == tx[2][1] && u3+dx == tx[3][0] && v3+dy == tx[3][1] {
			a, b := tr(iT)
			fmt.Printf("%d,%d\n", a+dx, b+dy)
			return
		}
	}
	fmt.Println("-")
}
