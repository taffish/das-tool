# DAS Tool

DAS Tool scores genome bins from multiple metagenomic binning tools and selects a nonredundant set.

DAS Tool is developed by the [DAS Tool project](https://github.com/cmks/DAS_Tool). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `das_tool` · `1.1.7-r1`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/das_tool/1.1.7-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/das-tool) and [GHCR](https://github.com/taffish/das-tool/pkgs/container/das-tool).

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

**DAS Tool 1.1.7** includes the bacterial and archaeal single-copy gene database. Put the selected command after the TAFFISH launcher.

- `DAS_Tool` scores and selects bins from assignments you supply. Initial binning programs are separate.
- `Fasta_to_Contig2Bin.sh` converts FASTA bins to a table. `Contigs2Bin_to_Fasta.sh` converts a table and assembly to FASTA bins.
- Bundled search and sequence tools include `diamond`, `blastp`, `makeblastdb`, `prodigal` and `pullseq`. USEARCH is excluded.

The assembly must be uncompressed. Use simple paths without spaces or shell metacharacters.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install das_tool 1.1.7-r1
```

## Data and Databases

<details>
<summary>Resources, Database, and Platform</summary>

The image has native `linux/amd64` and `linux/arm64` builds. No network, GPU,
service, or host bioinformatics command is required for the packaged DIAMOND
and BLASTP paths. The upstream SCG database is included in the image; it is not
downloaded at runtime. `--threads` controls Prodigal splitting and the selected
search backend. Memory and temporary storage scale with assembly/protein size.

For a custom database, provide `bac.all.faa`, `arc.all.faa`, `bac.scg.faa`,
`arc.scg.faa`, `bac.scg.lookup`, and `arc.scg.lookup` in one directory. The
wrapper's normal working-directory mount makes project-relative paths visible.

The validated unpacked image size is 512.3 MB on amd64 and 536.3 MB on arm64.
The largest app-specific component is the required upstream SCG database
(about 82 MiB); the self-contained smoke fixture is about 6.4 MiB. No package
caches, build sources, compilers, static archives, or material development-
header tree are retained in the final image.

</details>

## Quick Start

Use a `bins/` directory containing one `.fasta` file per bin. Reserve an unused `metabat.contigs2bin.tsv` path for redirection.

```sh
taf-das_tool-v1.1.7-r1 Fasta_to_Contig2Bin.sh  -i bins/ -e fasta > metabat.contigs2bin.tsv
```

Check `metabat.contigs2bin.tsv` for two tab-separated columns of contig and bin IDs without a header.

## Usage

Show TAFFISH wrapper metadata and upstream identity:

```sh
taf-das_tool --help
taf-das_tool --version
taf-das_tool -- --version
taf-das_tool -- --help
```

Combine two binning predictions and export selected bins:

```sh
mkdir -p results
taf-das_tool -- \
  -i metabat.contigs2bin.tsv,maxbin.contigs2bin.tsv \
  -l metabat,maxbin \
  -c assembly.fa \
  -o results/sample \
  --threads 8 \
  --write_bin_evals \
  --write_bins \
  --write_unbinned
```

Reuse existing protein predictions and choose BLASTP:

```sh
taf-das_tool -- \
  -i metabat.tsv,maxbin.tsv \
  -l metabat,maxbin \
  -c assembly.fa \
  -p assembly.proteins.faa \
  -o results/sample-blast \
  --search_engine blastp \
  --threads 8
```

Convert a directory of bin FASTA files:

```sh
taf-das_tool Fasta_to_Contig2Bin.sh \
  -i bins/ -e fasta > metabat.contigs2bin.tsv
```

Extract bin FASTA files from a table:

```sh
taf-das_tool Contigs2Bin_to_Fasta.sh \
  -i selected.contigs2bin.tsv \
  -a assembly.fa \
  -o selected-bins
```

The helper scripts print usage with `-h` but inherit upstream's nonzero help
exit status. `taf-das_tool diamond version`, `taf-das_tool blastp -version`,
and similar calls expose packaged dependency commands through command mode.

### TAFFISH help

```sh
taf-das_tool-v1.1.7-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/das_tool/1.1.7-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Inputs

| Input | Meaning | Notes |
| --- | --- | --- |
| `-i`, `--bins` | comma-separated contig-to-bin tables | exactly two tab-separated columns; no header |
| `-c`, `--contigs` | assembly FASTA | must be uncompressed and have unique contig IDs |
| `-l`, `--labels` | comma-separated source labels | count should match the number of tables |
| `-p`, `--proteins` | optional predicted proteins | Prodigal-style IDs such as `contig_1`; skips prediction |
| `--dbDirectory` | optional SCG database directory | must contain all six bacterial/archaeal FASTA and lookup files |

Contig IDs in all tables must occur in the assembly. DAS Tool trims FASTA
descriptions after the first whitespace when matching identifiers.

### Output Notes

`-o PREFIX` is a basename, not only a directory. Principal outputs include:

- `PREFIX_DASTool_summary.tsv`: selected bins with SCG completeness/redundancy
- `PREFIX_DASTool_contig2bin.tsv`: selected (and optionally unbinned) contigs
- `PREFIX_allBins.eval`: input-bin evaluation when `--write_bin_evals` is set
- `PREFIX_DASTool_bins/*.fa`: selected bin FASTA files with `--write_bins`
- `PREFIX_proteins.faa` and per-domain `.scg` files: reusable intermediate data
- `PREFIX_DASTool.log`: parameters, dependency paths, progress, and diagnostics

Use a fresh output prefix. Several upstream outputs append within a run and the
program does not provide a general force/atomic-output contract.

## Technical Details

Release: [v1.1.7-r1](https://github.com/taffish/das-tool/tree/v1.1.7-r1) · [Package manifest](https://github.com/taffish/das-tool/blob/36bdb6fec194289b307e889efdec9254bc6931a6/taffish.toml) · Image: `ghcr.io/taffish/das-tool:1.1.7-r1`

<details>
<summary>Package overview</summary>

`das_tool` packages DAS Tool for TAFFISH. DAS Tool combines bin assignments
from multiple metagenomic binners, scores them with bacterial and archaeal
single-copy genes, and selects an optimized non-redundant bin set.

Package identity:

- name: `das_tool`
- command: `taf-das_tool`
- kind: `tool`
- TAFFISH version: `1.1.7-r1`
- container: `ghcr.io/taffish/das-tool:1.1.7-r1`
- native platforms: `linux/amd64`, `linux/arm64`
- TAFFISH app license: Apache-2.0
- upstream: [cmks/DAS_Tool 1.1.7](https://github.com/cmks/DAS_Tool/releases/tag/1.1.7)
- upstream runtime identity: `DAS Tool 1.1.7`

</details>

<details>
<summary>Installation notes and alternatives</summary>

```sh
taf install das_tool
```

This installs the `taf-das_tool` command and its versioned TAFFISH wrapper.

</details>

<details>
<summary>What This App Packages</summary>

The image installs the pinned upstream 1.1.7 scripts and its bundled bacterial
and archaeal SCG database. It provides R with `data.table`, `docopt`, and
`magrittr`; Ruby; Prodigal; Pullseq; DIAMOND; BLAST+; and the Unix tools called
by the upstream shell/R/Ruby layers.

The default TAFFISH command is the unmodified upstream `DAS_Tool` entry point.
The two upstream format helpers are also exposed through automatic command mode.

</details>

<details>
<summary>Scope</summary>

This app supports:

- any positive number of tab-separated contig-to-bin predictions from one assembly
- built-in bacterial and archaeal SCG discovery with DIAMOND (default) or BLASTP
- upstream Prodigal gene prediction, including its multi-process path
- supplied Prodigal-format proteins and `--resume` with existing SCG calls
- bin evaluation, selected-bin FASTA export, and unbinned-contig reporting
- custom compatible SCG data through `--dbDirectory`
- conversion between FASTA-bin directories and contig-to-bin tables

This app does not package MetaBAT, MaxBin, CONCOCT, VAMB, or another upstream
binner. Their results are inputs. It also does not package proprietary USEARCH;
use `--search_engine diamond` or `--search_engine blastp`. USEARCH is an
upstream optional alternative, not required by the default or recommended path.

</details>

<details>
<summary>Container Contents and Dependency Closure</summary>

| Command/runtime | Why it is present | Coverage |
| --- | --- | --- |
| `DAS_Tool`, `Rscript` | primary R scoring and selection path | identity, pipeline, BLAST, resume |
| `ruby`, `diamond`, `blastp`, `makeblastdb` | SCG search scripts and both open search backends | pipeline and BLAST smoke |
| `prodigal`, `pullseq` | gene prediction, candidate extraction, and bin export | pipeline and helper smoke |
| `Fasta_to_Contig2Bin.sh` | FASTA bins to a two-column table | helper smoke |
| `Contigs2Bin_to_Fasta.sh` | table plus assembly to bin FASTA files | helper smoke |
| Bash, Perl, GNU awk, coreutils, grep, sed, unzip | upstream script calls and database fallback | existence plus functional smoke |

The validated images contain R 4.2.2 with data.table 1.14.8, docopt 0.7.1,
and magrittr 2.0.3; Ruby 3.1.2; Prodigal 2.6.3; Pullseq 1.0.2;
DIAMOND 2.1.3; and BLAST+ 2.12.0. Debian security revisions may differ on a
later rebuild; each architecture retains its exact Debian and R package
inventory in the image rather than treating this summary as a lock file.

The installed source, upstream notices, R and Debian package inventories, and
source checksum are retained under `/opt/das_tool/share/`.

</details>

<details>
<summary>Testing</summary>

Six independent offline smoke cases cover the exact version/help and R modules,
both conversion helpers, a full two-thread Prodigal+DIAMOND path with bin
exports, a BLASTP path using supplied proteins, resume behavior, and retained
database/provenance/licenses. Each case is self-contained and is intended to be
run in a fresh container. Dockerfile self-checks deliberately stay lightweight
for QEMU-based arm64 builds; the real analysis paths run only as runtime smoke.

The fixture is a reduced, SCG-bearing subset derived from the upstream 1.1.7
sample. It does not replace validation on production assemblies and binner sets.

</details>

## Troubleshooting

### Boundaries and Troubleshooting

- Use simple paths without spaces or shell metacharacters. Upstream 1.1.7
  builds several shell command strings without robust path quoting.
- Compressed assembly FASTA is rejected upstream; decompress it first.
- A short docopt error usually means an invalid or misspelled CLI option.
- `No single copy genes predicted` means the proteins/database/search found no
  supported SCGs; it is not repaired by lowering only the score threshold.
- `--resume` requires matching nonempty `PROTEINS.bacteria.scg` and/or
  `PROTEINS.archaea.scg` files from an earlier compatible run.
- The bundled smoke fixture proves execution and output contracts, not MAG
  quality, binner choice, or suitable scientific scoring thresholds.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: BSD-3-Clause-LBNL.

TAFFISH app packaging is Apache-2.0. DAS Tool retains its upstream
BSD-3-Clause-LBNL terms and notices. The embedded SCG-finder Ruby scripts retain
their MIT notices in the installed source. Packaged third-party programs and R
packages retain their own licenses in the Debian package documentation.

For scientific use, cite Sieber CMK et al., *Nature Microbiology* 3, 836-843
(2018), doi: [10.1038/s41564-018-0171-1](https://doi.org/10.1038/s41564-018-0171-1),
PMID: [29807988](https://pubmed.ncbi.nlm.nih.gov/29807988/).

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
