<?php
$in = stream_get_contents(STDIN);
preg_match('/seed:\s*([A-Za-z]+)/i', $in, $m1);
preg_match('/start:\s*(\d+)/i', $in, $m2);
preg_match('/length:\s*(\d+)/i', $in, $m3);
$seed = $m1[1];
$start = (int)$m2[1];
$len = (int)$m3[1];
$s = strlen($seed);

function charAt(int $p, string $seed, int $s): string {
    while ($p > $s) {
        $d = $p - $s;
        $N = (int)ceil((-1 + sqrt(1 + 8 * $d)) / 2);
        if ($N < 1) $N = 1;
        while ($s + intdiv($N * ($N + 1), 2) < $p) $N++;
        while ($N > 1 && $s + intdiv(($N - 1) * $N, 2) >= $p) $N--;
        $prev = $s + intdiv($N * ($N - 1), 2);
        $k = $p - $prev;
        $p = 2 * $N - $k;
    }
    return $seed[$p - 1];
}

function pw(int $start, int $len, string $seed, int $s): string {
    $r = '';
    for ($i = 0; $i < $len; $i++) {
        $r .= charAt($start + $i, $seed, $s);
    }
    return $r;
}

echo pw($start, $len, $seed, $s), PHP_EOL;
echo pw($start + 100000000000000, $len, $seed, $s), PHP_EOL;
