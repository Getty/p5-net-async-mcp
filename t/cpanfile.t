#!/usr/bin/env perl

use strict;
use warnings;
use File::Spec;
use FindBin;
use Test::More;

my $cpanfile = File::Spec->catfile( $FindBin::Bin, File::Spec->updir, 'cpanfile' );

plan skip_all => 'cpanfile is not part of the distribution' unless -f $cpanfile;

open my $fh, '<', $cpanfile or die "cannot read $cpanfile: $!";
my %runtime;
my $in_test = 0;
while ( my $line = <$fh> ) {
    if ( $line =~ /^\s*on\s+test\s*=>\s*sub\s*\{/ ) { $in_test = 1; next }
    if ( $in_test && $line =~ /^\s*\};/ )            { $in_test = 0; next }
    next if $in_test;
    $runtime{$1} = $2 if $line =~ /^\s*requires\s+'([^']+)'(?:\s*,\s*'([^']+)')?/;
}
close $fh;

# The modules use async/await from Future::AsyncAwait, which needs perl 5.016.
# The floor stands in the runtime phase, so an older perl stops at configure
# time (NA) instead of failing on its dependencies (FAIL).
is( $runtime{perl}, '5.016', 'the runtime requirements name perl 5.016 as the floor' );

# parent is core since perl 5.10.1; the declared floor covers it.
ok( !exists $runtime{parent}, 'parent is not declared, the perl floor covers it' );

done_testing;
