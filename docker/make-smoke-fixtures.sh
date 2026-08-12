#!/bin/sh
set -eu

source_root=${1:?source root is required}
output_root=${2:?output root is required}

test ! -e "$output_root" || {
  echo "fixture output already exists: $output_root" >&2
  exit 1
}

mkdir -p "$output_root/.work"

cat \
  "$source_root/sample_data/sample.human.gut_concoct_contigs2bin.tsv" \
  "$source_root/sample_data/sample.human.gut_maxbin2_contigs2bin.tsv" \
  "$source_root/sample_data/sample.human.gut_metabat_contigs2bin.tsv" \
  "$source_root/sample_data/sample.human.gut_tetraESOM_contigs2bin.tsv" \
  | cut -f1 | sort -u > "$output_root/.work/binned.ids"

awk '{ id=$1; sub(/_[0-9]+$/, "", id); print id }' \
  "$source_root/sample_output/DASToolRun1_proteins.faa.bacteria.scg" \
  "$source_root/sample_output/DASToolRun1_proteins.faa.archaea.scg" \
  | awk '!seen[$0]++' > "$output_root/.work/scg.ids"

awk 'NR==FNR { binned[$1]=1; next } ($1 in binned)' \
  "$output_root/.work/binned.ids" "$output_root/.work/scg.ids" \
  | head -n 48 > "$output_root/.work/selected.ids"

test "$(wc -l < "$output_root/.work/selected.ids")" -ge 12

awk 'NR==FNR { wanted[$1]=1; next }
     /^>/ { id=$1; sub(/^>/, "", id); keep=(id in wanted) }
     keep' \
  "$output_root/.work/selected.ids" \
  "$source_root/sample_data/sample.human.gut_contigs.fa" \
  > "$output_root/tiny.contigs.fa"

for name in concoct maxbin2 metabat tetraESOM; do
  awk -F '\t' 'NR==FNR { wanted[$1]=1; next } ($1 in wanted)' \
    "$output_root/.work/selected.ids" \
    "$source_root/sample_data/sample.human.gut_${name}_contigs2bin.tsv" \
    > "$output_root/tiny.${name}.contigs2bin.tsv"
done

awk 'NR==FNR { wanted[$1]=1; next }
     /^>/ {
       protein=$1; sub(/^>/, "", protein)
       contig=protein; sub(/_[0-9]+$/, "", contig)
       keep=(contig in wanted)
     }
     keep' \
  "$output_root/.work/selected.ids" \
  "$source_root/sample_output/DASToolRun1_proteins.faa" \
  > "$output_root/tiny.proteins.faa"

for domain in bacteria archaea; do
  awk 'NR==FNR { wanted[$1]=1; next } {
         contig=$1; sub(/_[0-9]+$/, "", contig)
         if (contig in wanted) print
       }' \
    "$output_root/.work/selected.ids" \
    "$source_root/sample_output/DASToolRun1_proteins.faa.${domain}.scg" \
    > "$output_root/tiny.proteins.faa.${domain}.scg"
done

test -s "$output_root/tiny.contigs.fa"
test -s "$output_root/tiny.proteins.faa"
test -s "$output_root/tiny.proteins.faa.bacteria.scg"
test "$(cat "$output_root"/tiny.*.contigs2bin.tsv | wc -l)" -gt 0

{
  printf 'fixture_source=upstream sample_data and sample_output from DAS_Tool 1.1.7\n'
  printf 'selected_contigs=%s\n' "$(wc -l < "$output_root/.work/selected.ids")"
  printf 'fixture_purpose=offline runtime smoke only, not a production validation dataset\n'
} > "$output_root/fixture.txt"

rm -rf "$output_root/.work"
