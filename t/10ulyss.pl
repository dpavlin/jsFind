#!/usr/bin/perl

use strict;
use warnings;

use Test::More tests => 5;
use blib;
use jsFind;
use Data::Dumper;

BEGIN { use_ok('jsFind'); }

my $t = new jsFind B => 100;

ok(-e "t/ulyss12.txt", "The Project Gutenberg EBook of Ulysses, by James Joyce");

my $p = 0;
my $text = '';
my %words;
my $max = 1;

my $res;

ok(open(U, "t/ulyss12.txt"), "open ulyss12.txt");
while(<U>) {
	chomp;
	if (/^\s*$/) {
		$p++;

		diag "paragraph $p";

		my %usage;
		foreach (split(/\s+/,lc($text))) {
			$usage{$_}++;
		}

		foreach my $word (keys %usage) {

			$words{$word} += $usage{$word};

			$res->{$word}->{$p} = $usage{$word};

			$t->B_search(
				Key => $word,
				Data => { "$p" => {
					t => "Ulyss paragraph $p",
					f => $usage{$word},
					},
				},
				Insert => 1,
				Append => 1,
			);
		}

		$text = '';

		last if ($max && $max == $p);
	} else {
		$text .= $_;
	}

}

my $test_data = Dumper($res);
$test_data =~ s/=>/:/gs;
$test_data =~ s/\$VAR1/var test_data/;
open(JS, "> html/test_data.js") || die "can't open test_data.js: $!";
print JS $test_data;
close(JS);

ok($test_data, "test_data saved");

#my $sum = 0;
#foreach my $w (keys %words) {
#	print STDERR "$w: $words{$w}\n";
#	$sum += $words{$w};
#}

my $total_words = scalar keys %words;

cmp_ok($t->to_jsfind("./html/ulyss"), '==', $total_words, " jsfind index with $total_words words");
