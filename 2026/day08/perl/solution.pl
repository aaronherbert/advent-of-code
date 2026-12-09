use strict;
use warnings;

local $/;
my $in = <STDIN>;
my ($seed)  = $in =~ /Seed:\s*([A-Za-z]+)/i;
my ($start) = $in =~ /start:\s*(\d+)/i;
my ($len)   = $in =~ /length:\s*(\d+)/i;
my $n = length $seed;

sub charat {
    my ($p) = @_;
    while ($p > $n) {
        my $N = int((sqrt(8 * ($p - $n) + 1) - 1) / 2);
        $N = 1 if $N < 1;
        $N-- while $N > 1 && $n + $N * ($N - 1) / 2 >= $p;
        $N++ while $n + $N * ($N + 1) / 2 < $p;
        my $prev = $n + $N * ($N - 1) / 2;
        my $j = $p - $prev;
        $p = 2 * $N - $j;
    }
    return substr($seed, $p - 1, 1);
}

sub solve {
    my ($s) = @_;
    my $r = '';
    $r .= charat($s + $_) for 0 .. $len - 1;
    return $r;
}

print solve($start), "\n";
print solve($start + 100000000000000), "\n";
