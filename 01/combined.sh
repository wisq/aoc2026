#!/bin/sh

set -e

tmpfile="`mktemp ./XXXXXXXX.tmp`"

product () {
	desc="$1"
	read -r n1
	read -r n2
	read -r n3
	product=$(($n1 * $n2 * $n3))
	echo "$desc: $n1 x $n2 x $n3 = $product"
}

sort \
	| uniq -c \
	| sort -nr \
	| cut -c9- \
	> $tmpfile

head -3 $tmpfile | product "Most common"
tail -3 $tmpfile | product "Least common"
rm -f $tmpfile
