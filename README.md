# FASTQ Stats Toolkit

A small Bash tool that reports basic quality-control statistics for FASTQ files: read count, mean read length, GC content and duplicate reads. It reads plain (`.fq`) and gzip-compressed (`.fq.gz`) files, checks its input, and fails with a clear message on bad input.

I built it to practise Unix and bash skills used in genomics QC. It uses only public, simulated data (no patient data).

## Requirements

- Linux (developed on Fedora) with bash, awk, gzip and git
- [Miniforge](https://github.com/conda-forge/miniforge) (conda/mamba)
- ShellCheck (optional, for linting): `sudo dnf install ShellCheck`

## Setup

```bash
mamba create -n p1 -c conda-forge -c bioconda seqkit wgsim ncbi-datasets-cli
mamba activate p1
```

## Get the test data

The test data is the *E. coli* K-12 reference genome (NCBI accession GCF_000005845.2) with simulated paired-end reads. The `data/` folder is not tracked in git, so recreate it like this:

```bash
mkdir -p data results
cd data
datasets download genome accession GCF_000005845.2 --include genome
unzip ncbi_dataset.zip
wgsim -N 100000 -1 100 -2 100 ncbi_dataset/data/GCF_000005845.2/*.fna r1.fq r2.fq
cd ..
```

This creates 100,000 read pairs of 100 bases each (`data/r1.fq` and `data/r2.fq`).

## Usage

```bash
./scripts/fastq_stats.sh [-m min_len] <reads.fq[.gz]>...
```

| Option | Meaning |
| --- | --- |
| `-m <n>` | Ignore reads shorter than `n` bases (default: 0) |
| `-h` | Show usage and exit |

Example:

```bash
./scripts/fastq_stats.sh data/r1.fq data/r2.fq
```

Example output (replace with your own results):

```text
file	reads	mean_len	gc_pct	dup_reads
data/r1.fq	100000	100.0	xx.xx	xx
data/r2.fq	100000	100.0	xx.xx	xx
```

Save the table and view it aligned:

```bash
./scripts/fastq_stats.sh data/r1.fq data/r2.fq > results/summary.tsv
column -t -s $'\t' results/summary.tsv
```

## Output columns

| Column | Meaning |
| --- | --- |
| `file` | Input file name |
| `reads` | Number of reads counted (after the `-m` filter) |
| `mean_len` | Mean read length in bases |
| `gc_pct` | Percentage of G and C bases across all counted reads |
| `dup_reads` | Number of extra copies of identical read sequences (a sequence seen 3 times adds 2) |

## Error handling

- No arguments: prints usage and exits with code 1
- File not found: prints an error to stderr and exits with code 1
- Empty file or no reads left after filtering: prints an error to stderr and exits with code 1
- Strict mode (`set -euo pipefail`): the script stops on errors, unset variables and failed pipe stages

## Checks

The numbers were checked against `seqkit stats`, and the script is clean under ShellCheck:

```bash
seqkit stats data/r1.fq
shellcheck scripts/fastq_stats.sh
```

## Limitations and ideas for improvement

- The duplicate count keeps all distinct sequences in memory, which is fine for small files but does not scale to large sequencing runs.
- Only sequence lines are analysed. Quality scores are not summarised yet.
- Possible next steps: add mean base quality, support paired-end summaries, and port the logic to a Nextflow or Snakemake workflow.

## What I learned

- FASTQ structure: 4 lines per read (header, sequence, `+`, quality)
- Combining small Unix tools (`awk`, `sort`, `uniq`) in pipelines
- Writing robust bash: strict mode, argument parsing with `getopts`, input validation
- Keeping a project reproducible with an environment, documented commands and git
