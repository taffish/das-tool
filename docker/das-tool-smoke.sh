#!/bin/sh
set -eu

mode=${1:-}
data=/opt/das_tool/share/testdata/tiny

identity() {
  DAS_Tool --version 2>&1 | grep -Fx 'DAS Tool 1.1.7' >/dev/null
  DAS_Tool --help 2>&1 | grep -F -- '--search_engine=<search_engine>' >/dev/null
  Rscript --vanilla -e "pkgs <- c('data.table','docopt','magrittr'); stopifnot(all(vapply(pkgs, requireNamespace, logical(1), quietly=TRUE))); cat('das-tool-r-runtime-ok\n')" \
    | grep -Fx 'das-tool-r-runtime-ok' >/dev/null
  test -s /opt/das_tool/db/bac.all.faa
  test -s /opt/das_tool/db/arc.all.faa
  test -s /opt/das_tool/db/bac.scg.faa
  test -s /opt/das_tool/db/arc.scg.faa
  test -s /opt/das_tool/db/bac.scg.lookup
  test -s /opt/das_tool/db/arc.scg.lookup
}

helpers() {
  tmp=/tmp/taf-das-tool-helpers-$$
  trap 'rm -rf "$tmp"' 0 1 2 3 15
  mkdir -p "$tmp/bins"
  printf '>contig_a\nATGAAATAA\n' > "$tmp/bins/bin_a.fasta"
  printf '>contig_b\nATGCCCTAA\n' > "$tmp/bins/bin_b.fasta"
  cat "$tmp/bins/bin_a.fasta" "$tmp/bins/bin_b.fasta" > "$tmp/assembly.fa"
  Fasta_to_Contig2Bin.sh -i "$tmp/bins" -e fasta > "$tmp/contigs2bin.tsv"
  awk -F '\t' '$1 == "contig_a" && $2 == "bin_a" { found=1 } END { exit !found }' \
    "$tmp/contigs2bin.tsv"
  awk -F '\t' '$1 == "contig_b" && $2 == "bin_b" { found=1 } END { exit !found }' \
    "$tmp/contigs2bin.tsv"
  Contigs2Bin_to_Fasta.sh \
    -i "$tmp/contigs2bin.tsv" \
    -a "$tmp/assembly.fa" \
    -o "$tmp/extracted" >/dev/null
  grep -Fx '>contig_a' "$tmp/extracted/bin_a.fasta" >/dev/null
  grep -Fx '>contig_b' "$tmp/extracted/bin_b.fasta" >/dev/null
}

pipeline() {
  tmp=/tmp/taf-das-tool-pipeline-$$
  trap 'rm -rf "$tmp"' 0 1 2 3 15
  mkdir -p "$tmp"
  bins="$data/tiny.concoct.contigs2bin.tsv,$data/tiny.maxbin2.contigs2bin.tsv,$data/tiny.metabat.contigs2bin.tsv,$data/tiny.tetraESOM.contigs2bin.tsv"
  if ! DAS_Tool \
      -i "$bins" \
      -l concoct,maxbin2,metabat,tetraESOM \
      -c "$data/tiny.contigs.fa" \
      -o "$tmp/run" \
      --threads 2 \
      --score_threshold 0.01 \
      --write_bin_evals \
      --write_bins \
      --write_unbinned \
      --debug > "$tmp/stdout.log" 2>&1; then
    cat "$tmp/stdout.log" >&2
    test -f "$tmp/run_DASTool.log" && cat "$tmp/run_DASTool.log" >&2
    exit 1
  fi
  test -s "$tmp/run_proteins.faa"
  test -s "$tmp/run_proteins.faa.bacteria.scg"
  test -s "$tmp/run_DASTool_summary.tsv"
  test -s "$tmp/run_DASTool_contig2bin.tsv"
  test -s "$tmp/run_allBins.eval"
  find "$tmp/run_DASTool_bins" -type f -name '*.fa' -size +0c | grep -F '.fa' >/dev/null
  grep -F 'Predicting genes' "$tmp/stdout.log" >/dev/null
  grep -F 'Annotating single copy genes using diamond' "$tmp/stdout.log" >/dev/null
  grep -F 'Dereplicating, aggregating, and scoring bins' "$tmp/stdout.log" >/dev/null
}

blast() {
  tmp=/tmp/taf-das-tool-blast-$$
  trap 'rm -rf "$tmp"' 0 1 2 3 15
  mkdir -p "$tmp"
  cp "$data/tiny.proteins.faa" "$tmp/proteins.faa"
  bins="$data/tiny.concoct.contigs2bin.tsv,$data/tiny.maxbin2.contigs2bin.tsv,$data/tiny.metabat.contigs2bin.tsv,$data/tiny.tetraESOM.contigs2bin.tsv"
  if ! DAS_Tool \
      -i "$bins" \
      -l concoct,maxbin2,metabat,tetraESOM \
      -c "$data/tiny.contigs.fa" \
      -o "$tmp/run" \
      --proteins "$tmp/proteins.faa" \
      --search_engine blastp \
      --threads 2 \
      --score_threshold 0.01 \
      --write_bin_evals > "$tmp/stdout.log" 2>&1; then
    cat "$tmp/stdout.log" >&2
    test -f "$tmp/run_DASTool.log" && cat "$tmp/run_DASTool.log" >&2
    exit 1
  fi
  test -s "$tmp/proteins.faa.bacteria.scg"
  test -s "$tmp/run_DASTool_summary.tsv"
  test -s "$tmp/run_allBins.eval"
  grep -F 'Annotating single copy genes using blast' "$tmp/stdout.log" >/dev/null
}

resume() {
  tmp=/tmp/taf-das-tool-resume-$$
  trap 'rm -rf "$tmp"' 0 1 2 3 15
  mkdir -p "$tmp"
  cp "$data/tiny.proteins.faa" "$tmp/proteins.faa"
  cp "$data/tiny.proteins.faa.bacteria.scg" "$tmp/proteins.faa.bacteria.scg"
  cp "$data/tiny.proteins.faa.archaea.scg" "$tmp/proteins.faa.archaea.scg"
  bins="$data/tiny.concoct.contigs2bin.tsv,$data/tiny.maxbin2.contigs2bin.tsv,$data/tiny.metabat.contigs2bin.tsv,$data/tiny.tetraESOM.contigs2bin.tsv"
  if ! DAS_Tool \
      -i "$bins" \
      -l concoct,maxbin2,metabat,tetraESOM \
      -c "$data/tiny.contigs.fa" \
      -o "$tmp/run" \
      --proteins "$tmp/proteins.faa" \
      --resume \
      --score_threshold 0.01 > "$tmp/stdout.log" 2>&1; then
    cat "$tmp/stdout.log" >&2
    exit 1
  fi
  test -s "$tmp/run_DASTool_summary.tsv"
  grep -F 'Skipping SCG prediction for SCG set: bacteria' "$tmp/stdout.log" >/dev/null
  grep -F 'Skipping SCG prediction for SCG set: archaea' "$tmp/stdout.log" >/dev/null
}

provenance() {
  test -s /opt/das_tool/share/doc/das_tool/README.md
  test -s /opt/das_tool/share/licenses/das_tool/license.txt
  test -s /opt/das_tool/share/licenses/das_tool/legal.txt
  test -s /opt/das_tool/share/provenance/debian-packages.tsv
  test -s /opt/das_tool/share/provenance/r-packages.tsv
  test -s "$data/fixture.txt"
  grep -Fx 'tag=1.1.7' /opt/das_tool/share/provenance/source.txt >/dev/null
  grep -Fx 'commit=bb0954f4f45a2340e9cb9b896d412e477c6c49fc' /opt/das_tool/share/provenance/source.txt >/dev/null
  grep -Fx 'source_sha256=3633b69242209ceee9cd523e3458adbe89da9c52ecd8724afef2e2099923c56c' /opt/das_tool/share/provenance/source.txt >/dev/null
}

buildtime() {
  DAS_Tool --version 2>&1 | grep -Fx 'DAS Tool 1.1.7' >/dev/null
  DAS_Tool --help 2>&1 | grep -F -- '--write_bins' >/dev/null
  Rscript --vanilla -e "stopifnot(packageVersion('data.table') >= package_version('1.9.6')); stopifnot(packageVersion('docopt') >= package_version('0.7.1')); stopifnot(packageVersion('magrittr') >= package_version('2.0.1'))"
  command -v ruby prodigal pullseq diamond blastp makeblastdb gawk unzip >/dev/null
  test -s /opt/das_tool/db/bac.all.faa
  test -s /opt/das_tool/db/arc.all.faa
}

case "$mode" in
  identity) identity ;;
  helpers) helpers ;;
  pipeline) pipeline ;;
  blast) blast ;;
  resume) resume ;;
  provenance) provenance ;;
  buildtime) buildtime ;;
  *)
    echo "usage: das-tool-smoke {identity|helpers|pipeline|blast|resume|provenance|buildtime}" >&2
    exit 2
    ;;
esac
