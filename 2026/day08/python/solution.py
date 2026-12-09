import sys, re
from math import isqrt

def main():
    data = sys.stdin.read()
    lines = [l for l in data.splitlines() if l.strip()]
    seed = re.findall(r'[A-Za-z]+', lines[0])[-1]
    nums = re.findall(r'\d+', data)
    start = int(nums[0])
    length = int(nums[1])
    s = len(seed)

    def get(p):
        while p > s:
            m = p - s
            n = max(1, (isqrt(8 * m + 1) - 1) // 2)
            while n * (n + 1) // 2 < m:
                n += 1
            while n > 1 and (n - 1) * n // 2 >= m:
                n -= 1
            prev = s + n * (n - 1) // 2
            k = p - prev - 1
            p = 2 * n - 1 - k
        return seed[p - 1]

    def word(st):
        return ''.join(get(st + i) for i in range(length))

    print(word(start))
    print(word(start + 100000000000000))

main()
