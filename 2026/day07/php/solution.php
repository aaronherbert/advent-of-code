<?php
const S = 1 << 30;
$lines = preg_split('/\R/', trim(stream_get_contents(STDIN)));
$pos = [];
$rules = [];
foreach ($lines as $l) {
    $l = trim($l);
    if ($l === '') continue;
    if (preg_match('/^(\w+) is at ([-+]?\d+),([-+]?\d+)$/', $l, $m)) {
        $pos[$m[1]] = [(int)$m[2] * S, (int)$m[3] * S];
    } elseif (preg_match('/^(\w+) is ([-+]?\d+),([-+]?\d+) from (\w+)$/', $l, $m)) {
        $rules[] = ['d', $m[1], (int)$m[2] * S, (int)$m[3] * S, $m[4]];
    } elseif (preg_match('/^(\w+) is between (\w+) and (\w+)$/', $l, $m)) {
        $rules[] = ['b', $m[1], $m[2], $m[3]];
    }
}
do {
    $prog = false;
    $rest = [];
    foreach ($rules as $r) {
        if ($r[0] === 'd') {
            [, $y, $dx, $dy, $x] = $r;
            $hy = isset($pos[$y]);
            $hx = isset($pos[$x]);
            if ($hy && $hx) continue;
            if ($hx) {
                $pos[$y] = [$pos[$x][0] + $dx, $pos[$x][1] + $dy];
                $prog = true;
            } elseif ($hy) {
                $pos[$x] = [$pos[$y][0] - $dx, $pos[$y][1] - $dy];
                $prog = true;
            } else {
                $rest[] = $r;
            }
        } else {
            [, $z, $a, $b] = $r;
            $hz = isset($pos[$z]);
            $ha = isset($pos[$a]);
            $hb = isset($pos[$b]);
            $cnt = (int)$hz + (int)$ha + (int)$hb;
            if ($cnt === 3) continue;
            if ($cnt === 2) {
                if (!$hz) {
                    $pos[$z] = [
                        intdiv($pos[$a][0] + $pos[$b][0], 2),
                        intdiv($pos[$a][1] + $pos[$b][1], 2),
                    ];
                } elseif (!$ha) {
                    $pos[$a] = [2 * $pos[$z][0] - $pos[$b][0], 2 * $pos[$z][1] - $pos[$b][1]];
                } else {
                    $pos[$b] = [2 * $pos[$z][0] - $pos[$a][0], 2 * $pos[$z][1] - $pos[$a][1]];
                }
                $prog = true;
            } else {
                $rest[] = $r;
            }
        }
    }
    $rules = $rest;
} while ($prog);

function fmt($v) {
    if ($v % S === 0) return (string)intdiv($v, S);
    return (string)($v / S);
}

foreach (['SHOVEL', 'X'] as $name) {
    if (isset($pos[$name])) echo fmt($pos[$name][0]) . "," . fmt($pos[$name][1]) . PHP_EOL;
    else echo "-" . PHP_EOL;
}
