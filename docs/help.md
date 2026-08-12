das_tool 1.1.7-r1

Purpose:
  Run DAS Tool 1.1.7 to score and combine metagenomic bin predictions into
  an optimized non-redundant bin set.

Usage:
  taf-das_tool -- --help
  taf-das_tool -- --version
  taf-das_tool -- -i BINS -c ASSEMBLY -o PREFIX [OPTIONS]

Typical run:
  mkdir -p results
  taf-das_tool -- \
    -i metabat.tsv,maxbin.tsv \
    -l metabat,maxbin \
    -c assembly.fa \
    -o results/sample \
    --threads 8 \
    --write_bin_evals --write_bins --write_unbinned

Reuse predicted proteins with BLASTP:
  taf-das_tool -- \
    -i metabat.tsv,maxbin.tsv -l metabat,maxbin \
    -c assembly.fa -p assembly.proteins.faa \
    -o results/sample-blast --search_engine blastp --threads 8

Main inputs:
  -i, --bins FILES       Comma-separated two-column contig-to-bin TSV files.
  -c, --contigs FILE     Uncompressed assembly FASTA with unique contig IDs.
  -l, --labels NAMES     Comma-separated labels matching the input table count.
  -p, --proteins FILE    Optional Prodigal-format proteins; skips prediction.
  -o, --outputbasename   Output prefix, including an optional directory path.

Common options:
  --search_engine NAME   diamond (default) or blastp in this image.
  -t, --threads N        Search threads; N > 1 also splits Prodigal work.
  --score_threshold N    Selection threshold; upstream default is 0.5.
  --write_bin_evals      Write quality estimates for every input bin.
  --write_bins           Export selected bins as FASTA files.
  --write_unbinned       Add unselected contigs to the output mapping.
  --resume               Reuse matching PROTEINS.*.scg files.
  --dbDirectory DIR      Use a compatible six-file SCG database directory.
  --debug                Add detailed tables and search output to the log.

Key outputs for PREFIX:
  _DASTool_summary.tsv       Selected-bin scores and SCG estimates.
  _DASTool_contig2bin.tsv    Selected and optionally unbinned contigs.
  _allBins.eval              Input-bin evaluations when requested.
  _DASTool_bins/*.fa         Selected bin FASTA files when requested.
  _proteins.faa              Predicted proteins when -p is omitted.
  _proteins.faa.*.scg        Bacterial and archaeal SCG assignments.
  _DASTool.log               Parameters, dependency paths, and diagnostics.

Packaged commands:
  DAS_Tool                    Default scoring and bin-selection command.
  Fasta_to_Contig2Bin.sh      Convert bin FASTA files to a mapping table.
  Contigs2Bin_to_Fasta.sh     Extract bin FASTA files from table + assembly.
  diamond, blastp, prodigal   Packaged search and prediction dependencies.

Helper examples:
  taf-das_tool Fasta_to_Contig2Bin.sh -i bins/ -e fasta > bins.tsv
  taf-das_tool Contigs2Bin_to_Fasta.sh \
    -i selected.tsv -a assembly.fa -o selected-bins
  taf-das_tool diamond version

Platform and data:
  Native linux/amd64 and linux/arm64 images are provided.
  The bacterial and archaeal SCG database is bundled; normal runs are offline.
  No GPU or service is required. CPU, memory, and scratch use scale with data.

Boundaries:
  Input binning programs are not packaged; provide their contig assignments.
  Proprietary USEARCH is not bundled; use diamond or blastp.
  Assembly gzip input is rejected upstream and must be decompressed first.
  Use paths without spaces or shell metacharacters because upstream scripts
  construct several helper command lines without robust shell quoting.
  Use a fresh output prefix; there is no general force/atomic-output contract.
  Tiny smoke results prove execution, not biological quality or thresholds.
  Helper -h output follows upstream and may return a nonzero status.

Wrapper and upstream help:
  taf-das_tool --help             Show this TAFFISH manual.
  taf-das_tool --version          Show TAFFISH package identity.
  taf-das_tool -- --help          Show upstream DAS_Tool help.
  taf-das_tool -- --version       Show upstream DAS Tool 1.1.7 identity.
  taf-das_tool --compile          Print the generated wrapper shell.
Detailed documentation:
  https://github.com/taffish/das-tool
  https://github.com/cmks/DAS_Tool/blob/1.1.7/README.md
