<?php
$adj = [];
foreach (preg_split('/\R/', trim(stream_get_contents(STDIN))) as $line) {
    $line = trim($line);
    if ($line === '') continue;
    [$a, $rest] = explode('-', $line, 2);
    $a = (int)$a;
    foreach (explode(',', $rest) as $b) {
        $b = (int)$b;
        $adj[$a][$b] = true;
        $adj[$b][$a] = true;
    }
}
$cnt = count($adj);
$N = (int)round(sqrt($cnt));
$n = $N - 1;

function bfs($adj, $s) {
    $d = [$s => 0];
    $q = [$s];
    for ($i = 0; $i < count($q); $i++) {
        $u = $q[$i];
        foreach ($adj[$u] as $v => $_) {
            if (!isset($d[$v])) {
                $d[$v] = $d[$u] + 1;
                $q[] = $v;
            }
        }
    }
    return $d;
}

$corners = [];
foreach ($adj as $k => $s) if (count($s) == 2) $corners[] = $k;
$A = $corners[0];
$dA = bfs($adj, $A);
$B = null;
foreach ($corners as $c) if ($dA[$c] == $n) { $B = $c; break; }
$dB = bfs($adj, $B);

$pos = [];
foreach ($adj as $k => $_) {
    $x = intdiv($dA[$k] - $dB[$k] + $n, 2);
    $y = $dA[$k] - $x;
    $pos[$k] = [$x, $y];
}

$tg = [1 => [47, 30], 2 => [29, 59], 3 => [56, 35]];

function tr($p, $sw, $sx, $sy) {
    [$x, $y] = $p;
    if ($sw) { $t = $x; $x = $y; $y = $t; }
    return [$x * $sx, $y * $sy];
}

foreach ([0, 1] as $sw) foreach ([1, -1] as $sx) foreach ([1, -1] as $sy) {
    $p1 = tr($pos[1], $sw, $sx, $sy);
    $tx = $tg[1][0] - $p1[0];
    $ty = $tg[1][1] - $p1[1];
    $ok = true;
    foreach ([2, 3] as $id) {
        $p = tr($pos[$id], $sw, $sx, $sy);
        if ($p[0] + $tx != $tg[$id][0] || $p[1] + $ty != $tg[$id][1]) { $ok = false; break; }
    }
    if ($ok) {
        // part 1: middle light
        $mid = null;
        foreach ($pos as $k => $p) if ($p[0] * 2 == $n && $p[1] * 2 == $n) $mid = $k;
        $q = tr($pos[2026], $sw, $sx, $sy);
        echo $mid, PHP_EOL;
        echo ($q[0] + $tx), ",", ($q[1] + $ty), PHP_EOL;
        exit;
    }
}
