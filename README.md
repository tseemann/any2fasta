[![CI](https://github.com/tseemann/any2fasta/actions/workflows/CI.yml/badge.svg)](https://github.com/tseemann/any2fasta/actions/workflows/CI.yml)
[![GitHub release (latest by date)](https://img.shields.io/github/v/release/tseemann/any2fasta)](https://github.com/tseemann/any2fasta/releases)
[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
![Don't judge me](https://img.shields.io/badge/Language-Perl_5-steelblue.svg)
[![Bioconda Downloads](https://img.shields.io/conda/dn/bioconda/any2fasta.svg)](https://anaconda.org/bioconda/any2fasta)

# any2fasta

Convert various sequence formats to FASTA

## Quick start
```
% conda install -c bioconda any2fasta
% any2fasta genome.gbk > genome.fasta
% any2fasta seq.gbk.gz > seq.fasta
% any2fasta protein.pdb.bz2 > protein.fasta
```

## Motivation

<img src="any2fasta-logo.jpg" alt="any2fasta logo" width="256" align="right" />

You may wonder why this tool even exists.  Well, I tried to do the right
thing and use established tools like `readseq` and `seqret` from EMBOSS, but
they both mangled IDs containing `|` or `.` characters, and
there is no way to fix this behaviour.  This resulted in inconsistencies
between my `.gbk` and `.fna` versions of files in my pipelines.

Then you may wonder why I didn't use Bioperl or Biopython. Well they are
heavyweight libraries, and actually very slow at parsing Genbank files.
This script uses only core Perl modules, has no other dependencies, and
runs very quickly.

It supports many common sequence, alignment, assembly graph, and structure
formats (both uncompressed and compressed) — see
[Supported formats](#supported-formats) below.

## Installation

`any2fasta` has no dependencies except [Perl 5.18](https://www.perl.org/)
or higher. It only uses core modules, so no CPAN needed.

### Conda
```
% conda install -c bioconda any2fasta
```
### Direct script download
```
% cd /usr/local/bin  # choose a folder in your $PATH
% wget https://raw.githubusercontent.com/tseemann/any2fasta/master/any2fasta
% chmod +x any2fasta
```
### GitHub
```
% git clone https://github.com/tseemann/any2fasta.git
% cp any2fasta/any2fasta $HOME/.local/bin # choose a folder in your $PATH
```

## Test Installation

### Simple check
```
% ./any2fasta -v
any2fasta 1.0.18

% ./any2fasta -h
NAME
  any2fasta 1.0.18
SYNOPSIS
  Convert various sequence formats into FASTA
USAGE
  any2fasta [opts] file.{gb,gp,embl,dat,fa,fq,sam,gff,maf,gfa,clw,sth,nex,phy,pir,msf,pdb,cif}[.gz,bz2,zip] > output.fasta
OPTIONS
  -h       Print this help
  -v       Print version and exit
  -q       No output while running, only errors
  -k       Skip, don't die, on bad input files
  -n       Purify sequences: DNA='N' AA='X'
  -p       Force protein mode (disables auto-detect)
  -l       Lowercase the sequence
  -u       Uppercase the sequence
  -g       Include VERSION (GENBANK,EMBL)
  -s       Strip sequence descriptions (FASTA,FASTQ,GFF)
HOMEPAGE
  https://github.com/tseemann/any2fasta
END
```
### Extensive test
```
% bats $(dirname $(which any2fasta))/test/test.sh

 ✓ Script syntax check
 ✓ Version
 ...
 ✓ Multiple sequences with one bad one
 ✓ Allow skipping over bad files
```

## Examples
```
% any2fasta ref.gbk > ref.fna

% any2fasta in.fasta > out.fasta  # should behave like "cat"

% any2fasta prokka.gff > prokka.fna  # only if GFF has FASTA appended

% any2fasta - < file.gb > file.fasta  # '-' means stdin

% any2fasta genes.gff.gz > genes.ffn  # automatically decompresses

% any2fasta 1.gb 2.fa.gz 3.gff.bz2 - > out.fa  # multiple files and stdin

% any2fasta R1.fq.gz | bzip2 > R1.fa.bz2  # 'seqtk seq -A' is much faster

% any2fasta -q 23S.clw > 23S.aln  # gaps '-' will be preserved

% any2fasta pfam4321.sth > pfam4321.aln  # '.' gaps will become '-'
```

## Options

* `-h` prints the help message and exits
* `-v` prints the version and exits
* `-q` prevents logging messages and warnings from being printed (only errors)
* `-k` warns of bad inputs and continues on, rather than stopping with an error
* `-n` purifies sequences by replacing non-standard characters with `N` (DNA) or `X` (protein), preserving gaps
* `-p` forces protein mode (disables alphabet auto-detection)
* `-l` lowercases all sequence letters
* `-u` uppercases all sequence letters
* `-g` includes the sequence version in the ID (GenBank/GenPept and EMBL)
* `-s` removes `desc` from `>id desc` in FASTA, FASTQ, and GFF

## Supported formats

| Format | Common extensions | Description |
|---|---|---|
| [FASTA](https://www.ncbi.nlm.nih.gov/genbank/fastaformat/) | `.fasta`, `.fa`, `.fna`, `.ffn`, `.faa`, `.fsa` | Plain-text nucleotide or protein sequences with `>` header lines |
| [FASTQ](https://en.wikipedia.org/wiki/FASTQ_format) | `.fastq`, `.fq` | Sequencing reads storing nucleotide sequences with per-base quality scores |
| [SAM](https://samtools.github.io/hts-specs/SAMv1.pdf) | `.sam` | Sequence Alignment/Map tab-delimited alignment format (extracts primary read sequences in original orientation) |
| [GenBank / GenPept](https://www.ncbi.nlm.nih.gov/genbank/samplerecord/) | `.gb`, `.gbk`, `.gbff`, `.gp`, `.gpff` | NCBI flat files storing annotated nucleotide or protein sequences and metadata |
| [EMBL](https://ena-docs.readthedocs.io/en/latest/submit/fileprep/flat-file-example.html) | `.embl`, `.emb` | ENA/EMBL flat files storing annotated nucleotide sequences and metadata |
| [UniProt](https://web.expasy.org/docs/userman.html) | `.dat`, `.txt` | UniProtKB (Swiss-Prot / TrEMBL) flat files storing protein sequences and functional annotations |
| [GFF3](https://github.com/The-Sequence-Ontology/Specifications/blob/master/gff3.md) | `.gff`, `.gff3` | Tab-delimited genome feature annotations with an embedded `##FASTA` sequence section |
| [CLUSTAL](https://www.tbi.univie.ac.at/RNA/usage/io/msa.html) | `.clw`, `.clu`, `.aln` | Interleaved multiple sequence alignments of DNA or protein sequences (Clustal / MUSCLE) |
| [Stockholm](https://sonnhammer.sbc.su.se/Stockholm.html) | `.sth`, `.sto`, `.stk` | Annotated multiple sequence alignments used by Pfam, Rfam, and HMMER (including multi-alignment files) |
| [NEXUS](https://en.wikipedia.org/wiki/Nexus_file) | `.nex`, `.nxs`, `.nexus` | Phylogenetic data format storing multiple sequence alignments in `MATRIX` blocks (used by MrBayes, BEAST, PAUP*, IQ-TREE) |
| [PHYLIP](https://phylipweb.github.io/phylip/doc/main.html#inputfiles) | `.phy`, `.phylip` | Sequential or interleaved multiple sequence alignments used by RAxML, PhyML, PAML, and IQ-TREE |
| [PIR / NBRF](https://en.wikipedia.org/wiki/PIR_format) | `.pir`, `.nbrf` | Protein Information Resource / NBRF sequence format (used by MODELLER) with `>XX;id` headers and `*` terminators |
| [MSF / GCG](https://en.wikipedia.org/wiki/MSF_(file_format)) | `.msf` | GCG Multiple Sequence Format interleaved DNA or protein alignments (`//` separator; `.` and `~` gaps converted to `-`) |
| [MAF](https://genome.ucsc.edu/FAQ/FAQformat.html#format5) | `.maf` | UCSC Multiple Alignment Format storing local whole-genome alignment blocks (extracts `s` lines with coordinates and strand) |
| [GFA](https://github.com/GFA-spec/GFA-spec/blob/master/GFA1.md) | `.gfa` | Graphical Fragment Assembly v1 graph storing sequence segments (unitigs), links, and paths |
| [GFA2](https://github.com/GFA-spec/GFA-spec/blob/master/GFA2.md) | `.gfa2`, `.gfa` | Graphical Fragment Assembly v2 graph storing sequence segments with explicit lengths, edges, and paths |
| [PDB](https://www.wwpdb.org/documentation/file-format-content/format33/v3.3.html) | `.pdb`, `.ent` | Protein Data Bank 3D macromolecular structure files (extracts per-chain amino acid sequences from `SEQRES` records) |
| [mmCIF / PDBx](https://mmcif.wwpdb.org/) | `.cif`, `.mmcif` | Macromolecular Crystallographic Information File 3D structure format (extracts per-chain sequences from `_entity_poly`) |

All formats can also be compressed with `gzip` (`.gz`), `bzip2` (`.bz2`), `zip` (`.zip`), or any other format supported by your installed Perl's [`IO::Uncompress::AnyUncompress`](https://perldoc.perl.org/IO::Uncompress::AnyUncompress#DESCRIPTION) module.

## Issues

Submit feedback to the [Issue Tracker](https://github.com/tseemann/any2fasta/issues)

## License

[GPL v3](https://raw.githubusercontent.com/tseemann/any2fasta/master/LICENSE)

## Author

[Torsten Seemann](http://tseemann.github.io/)
