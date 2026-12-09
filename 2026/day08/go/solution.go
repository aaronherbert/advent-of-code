package main

import (
	"fmt"
	"io"
	"os"
	"strconv"
	"strings"
)

var seed string

func charAt(p int64) byte {
	l0 := int64(len(seed))
	for p >= l0 {
		lo, hi := int64(1), int64(400000000)
		for lo < hi {
			m := (lo + hi) / 2
			if l0+m*(m+1)/2 > p {
				hi = m
			} else {
				lo = m + 1
			}
		}
		n := lo
		prev := l0 + n*(n-1)/2
		j := p - prev
		p = 2*n - 2 - j
	}
	return seed[p]
}

func main() {
	data, _ := io.ReadAll(os.Stdin)
	var vals []string
	for _, ln := range strings.Split(string(data), "\n") {
		f := strings.Fields(ln)
		if len(f) == 0 {
			continue
		}
		vals = append(vals, f[len(f)-1])
	}
	seed = vals[0]
	start, _ := strconv.ParseInt(vals[1], 10, 64)
	length, _ := strconv.ParseInt(vals[2], 10, 64)
	for _, s := range []int64{start, start + 100000000000000} {
		b := make([]byte, length)
		for i := int64(0); i < length; i++ {
			b[i] = charAt(s - 1 + i)
		}
		fmt.Println(string(b))
	}
}
