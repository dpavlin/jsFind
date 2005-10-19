#!/usr/bin/perl

use strict;
use warnings;

use Test::More tests => 1;


SKIP: {
	my $xmllint=eval { `which xmllint` };

	skip "can't run xmllint", 1 unless ($xmllint);

	cmp_ok(system(qq{xmllint --noout html/*/*.xml html/*/*/*.xml html/*/*/*/*.xml }), '==', 0, "xmllint");
}

