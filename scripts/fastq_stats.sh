#!/usr/bin/env bash

set -e -u -o pipefail #error handeling'

usage() { echo "Usage: $0 [-m min_len] <file>..." >&2; }

#parse oprion
min_len=0
while getopts "m:h" opt; do
    case $opt in
        m) min_len=$OPTARG ;;
        h) usage; exit 0 ;;
        *) usage; exit 1 ;;
    esac
done
shift $((OPTIND - 1))

#check if at least 1 file is  there'
if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <reads.fq[.gz]>" >&2
    exit 1
fi

#checking  if the file  exists'
printf 'file\treads\tmean_len\tgc_pct\tdup_reads\n'

for f in "$@"; do
    if [[ ! -f "$f" ]]; then
        echo "Error: file not found: $f" >&2
        exit 1
    fi

    zcat -f "$f" | awk -v f="$f" -v min="$min_len" '
        NR%4==2 {
            if (length($0) < min) next      # 4.1: skip short reads
            n++; len+=length($0); gc+=gsub(/[GC]/,"&"); seq[$0]++
        }
        END {
            if (n==0) {                     # 4.5b: empty file fix
                print "Error: no reads in " f > "/dev/stderr"
                exit 1
            }
            dup=0
            for (s in seq) if (seq[s]>1) dup+=seq[s]-1
            printf "%s\t%d\t%.1f\t%.2f\t%d\n", f, n, len/n, 100*gc/len, dup
        }'
done
