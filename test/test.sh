#!/usr/bin/env bats

setup() {
  name="any2fasta"
  bats_require_minimum_version 1.5.0
  dir=$(dirname "$BATS_TEST_FILENAME")
  cd "$dir"
  bin="$dir/../$name"
  exe="$bin -q"
  FASTA_ID=">NZ_CHER02000075"
}

@test "Script syntax check" {
  run -0 perl -c "$dir/../$name"
}
@test "Version" {
  run -0 $exe -v
  [[ "${lines[0]}" =~ "$name" ]]
}
@test "Help" {
  run -0 $exe -h
  [[ "$output" =~ "USAGE" ]]
}
@test "No parameters" {
  run ! $exe
}
@test "Bad option" {
  run ! $exe -Y
  [[ "$output" =~ "Unknown option" ]]
  [[ ! "$output" =~ "USAGE" ]]
}
@test "Passing a folder" {
  run ! $exe $dir
  [[ "$output" =~ "directory" ]]
}
@test "Empty input" {
  run ! $exe /dev/null
  [[ "$output" =~ "ERROR" ]]
}

@test "Handle FASTA" {
  run -0 $exe test.fna
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
  [[ "${lines[0]}" =~ "Leptospira" ]]  
}
@test "Handle EMBL" {
  run -0 $exe test.embl
  [[ "${lines[0]}" == ">K02675" ]]  
}
@test "Handle UNIPROT" {
  run -0 $exe test.dat
  [[ "${lines[0]}" == ">12AH_CLOS4" ]]  
  [[ "${lines[1]}" =~ "MGIFDGKVAI" ]]  
  [[ "${lines[1]}" =~ "ITG~~KAKSI" ]]  
}
@test "Handle FASTQ" {
  run -0 $exe test.fq
  [[ "${lines[0]}" =~ ">ERR1163317.1" ]]  
  [[ "${lines[0]}" =~ "length=" ]]  
}
@test "Handle GENBANK" {
  run -0 $exe test.gbk
  [[ "${lines[0]}" =~ ">NZ_AHMY02000075" ]]  
}
@test "Handle GENPEPT" {
  run -0 $exe test.gp
  [[ "${lines[0]}" =~ ">KJK60552" ]]  
  [[ "${lines[1]}" =~ "mtaaqlptgsip" ]]
}
@test "Handle GFF" {
  run -0 $exe test.gff
  [[ "$output" =~ ">BAC_00033" ]]  
}
@test "Handle STOCKHOLM" {
  run -0 $exe test.sth
  [[ "$output" =~ ">O83071/259-312" ]]  
}
@test "Handle CLUSTAL" {
  run -0 $exe test.clw
  [[ "$output" =~ ">gene03" ]]  
}
@test "Handle GFA" {
  run -0 $exe test.gfa
  [[ "${lines[0]}" =~ ">225289" ]]
}
@test "Handle GFA2" {
  run -0 $bin test.gfa2
  [[ "$output" =~ "Detected GFA2 format" ]]
  [[ "$output" =~ ">seg1" ]]
  [[ "$output" =~ "ACGTACGTACGT" ]]
  [[ "$output" =~ ">seg2" ]]
  [[ "$output" =~ "TTGGAACC" ]]
  [[ ! "$output" =~ ">seg3" ]]
}
@test "Handle PDB" {
  run -0 $exe test.pdb
  [[ "$output" =~ ">1EK3-B" ]]  
}
@test "Handle MMCIF" {
  run -0 $bin -n test.cif
  [[ "$output" =~ "Detected MMCIF format" ]]
  [[ "$output" =~ ">1EK3-A" ]]
  [[ "$output" =~ ">1EK3-B" ]]
  [[ "$output" =~ ">1EK3-C" ]]
  [[ "$output" =~ "DIVMTQSPDSLAVSL" ]]
  [[ "$output" =~ "MVLSPADKTNVKAAW" ]]
}
@test "Handle SAM" {
  run -0 $bin test.sam
  [[ "$output" =~ "Detected SAM format" ]]
  [[ "$output" =~ ">read1" ]]
  [[ "$output" =~ "ACGTACGTACGT" ]]
  [[ "$output" =~ ">read2" ]]
  [[ "$output" =~ "AATTGGCC" ]]
  [[ ! "$output" =~ ">read3" ]]
  [[ ! "$output" =~ ">read4" ]]
}
@test "Handle NEXUS" {
  run -0 $bin test.nex
  [[ "$output" =~ "Detected NEXUS format" ]]
  [[ "$output" =~ ">taxon_1" ]]
  [[ "$output" =~ "ACGTACGTACGT" ]]
  [[ "$output" =~ "TTGGAACCTTGG" ]]
  [[ "$output" =~ ">taxon 2" ]]
}
@test "Handle PHYLIP" {
  run -0 $bin test.phy
  [[ "$output" =~ "Detected PHYLIP format" ]]
  [[ "$output" =~ ">seqA" ]]
  [[ "$output" =~ "ACGTACGTACGT" ]]
  [[ "$output" =~ "TTGGAACCTTGG" ]]
  [[ "$output" =~ ">seqC" ]]
}
@test "Handle PIR" {
  run -0 $bin -n test.pir
  [[ "$output" =~ "Detected PIR format" ]]
  [[ "$output" =~ ">CRAB_ANAPL ALPHA CRYSTALLIN" ]]
  [[ "$output" =~ "MDITIHNPLIRRPLFSWLAP" ]]
  [[ "$output" =~ ">TEST_DNA Example linear DNA" ]]
  [[ "$output" =~ "ACGTACGTACGT" ]]
  [[ ! "$output" =~ "\*" ]]
}
@test "Handle MSF" {
  run -0 $bin -n test.msf
  [[ "$output" =~ "Detected MSF format" ]]
  [[ "$output" =~ ">protA" ]]
  [[ "$output" =~ "MTCRAQLIAVPRASS--EAI" ]]
  [[ "$output" =~ ">protB" ]]
  [[ "$output" =~ "--CRAQLIAVPRASSLAEAI" ]]
  [[ "$output" =~ "ACAQKMRVS-" ]]
}
@test "Handle MAF" {
  run -0 $bin test.maf
  [[ "$output" =~ "Detected MAF format" ]]
  [[ "$output" =~ ">hg38.chr7:27578828-27578848(+)" ]]
  [[ "$output" =~ "AAA-GGGAATGTTAACCAAA" ]]
  [[ "$output" =~ ">mm10.chr6:53215344-53215363(-)" ]]
  [[ "$output" =~ ">mm10.chr6:53303881-53303891(+)" ]]
}

@test "GZIP compression" {
  run -0 $exe test.fna.gz
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
}
@test "BZIP2 compression" {
  run -0 $exe test.fna.bz2
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
}
@test "XZ compression" {
  skip
  run -0 $exe test.fna.xz
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
}
@test "ZSTD compression" {
  skip
  run -0 $exe test.fna.zst
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
}
@test "ZIP compression" {
  run -0 $exe test.fna.zip
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
}

@test "STDIN input" {
  run -0 $exe - < test.fna
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
}
@test "Compressed STDIN input" {
  run -0 $exe - < test.fna.gz
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
}

@test "Option -l lowercase" {
  run -0 $exe -l test.fna
  [[ "${lines[1]}" =~ "aacryantctc" ]]  
}
@test "Option -u uppercase" {
  run -0 $exe -u test.embl
  [[ "${lines[1]}" =~ "AGTCGCTTTTAA" ]]  
}
@test "Option -n deambiguate (DNA)" {
  run -0 $exe -n test.fna
  [[ "${lines[1]}" =~ "AACNNANTCTC" ]]  
}
@test "Option -n deambiguate (AA)" {
  run -0 $exe -n test.dat
  [[ "${lines[1]}" =~ "ITGXXKAKSI" ]]  
  [[ ! "$output" =~ "~~" ]]  
}
@test "Ensure proteins survive -n" {
  run -0 $exe -n test.gp
  [[ "${lines[1]}" =~ "mtaaqlptgsip" ]]
}
@test "Test protein auto-detection" {
  run -0 $bin -n test.faa
  [[ "$output" =~ "PROT" ]]
  [[ "$output" =~ "RVVLDGGVHRVPQRY" ]]
}
@test "GFF with no sequence" {
  run ! $exe -n test.noseq.gff
  [[ "$output" =~ "No sequences found" ]]  
}
@test "Multiple sequence inputs" {
  run -0 $exe test.fna test.embl test.pdb test.sth
  [[ "$output" =~ ">1EK3-B" ]]  
}
@test "Multiple sequences with one bad one" {
  run ! $exe test.fna test.jpg test.pdb test.sth
  [[ "$output" =~ "ERROR" ]]  
}
@test "Allow skipping over bad files" {
  run -0 $exe -k test.fna test.jpg test.embl
  [[ "$output" =~ ">K02675" ]]  
}

@test "Handle EMBL -g" {
  run -0 $exe -g test.embl
  [[ "${lines[0]}" =~ ">K02675.1" ]]  
}
@test "Handle GENBANK -g" {
  run -0 $exe -g test.gbk
  [[ "${lines[0]}" =~ ">NZ_AHMY02000075.1" ]]  
}

@test "Handle FASTA -s" {
  run -0 $exe -s test.fna
  [[ "${lines[0]}" =~ "$FASTA_ID" ]]  
  [[ ! "${lines[0]}" =~ "Leptospira" ]]  
}
@test "Handle FASTQ -s" {
  run -0 $exe -s test.fq
  [[ ! "${lines[0]}" =~ "length=" ]]  
}
@test "Handle GFF -s" {
  run -0 $exe -s test.gff
  [[ ! "$output" =~ "contig" ]]  
}
@test "Detect UNIPROT format" {
  run -0 $bin test.dat
  [[ "$output" =~ "Detected UNIPROT format" ]]
}
@test "Option -n preserves PDB protein" {
  run -0 $exe -n test.pdb
  [[ "${lines[0]}" == ">1EK3-A" ]]
  [[ ! "${lines[1]}" =~ "NNNN" ]]
}
@test "Option -n preserves STOCKHOLM protein" {
  run -0 $exe -n test.sth
  [[ ! "$output" =~ "NNNN" ]]
}
@test "Option -p force protein mode" {
  run -0 $exe -p -n test.fna
  [[ "${lines[1]}" =~ "AACRYANTCTC" ]]
}
@test "Reset protein mode between files" {
  run -0 $exe -n test.faa test.fna
  [[ "$output" =~ "AACNNANTCTC" ]]
}
@test "Multi-alignment STOCKHOLM with * and ~" {
  run -0 bash -c "printf '# STOCKHOLM 1.0\nseq1  ACGT~\n//\n# STOCKHOLM 1.0\nseq1  MKT*V\n//\n' | $exe -"
  [[ "${lines[0]}" == ">seq1" ]]
  [[ "${lines[1]}" == "ACGT~" ]]
  [[ "${lines[2]}" == ">seq1" ]]
  [[ "${lines[3]}" == "MKT*V" ]]
}
@test "CRLF STOCKHOLM" {
  run -0 bash -c "sed 's/\$/\r/' test.sth | $exe -"
  [[ "$output" =~ ">O83071/259-312" ]]
}
@test "Sequential wrapped PHYLIP" {
  run -0 bash -c "printf ' 3 24\nseqA ACGTACGTACGT\n     TTGGAACCTTGG\nseqB ACGGACGTACGT\n     TTGGAACCTTGA\nseqC ACGT--GTACGT\n     CCCCCCCCCCCC\n' | $exe -"
  [[ "${lines[0]}" == ">seqA" ]]
  [[ "${lines[2]}" == "TTGGAACCTTGG" ]]
  [[ "${lines[3]}" == ">seqB" ]]
  [[ "${lines[6]}" == ">seqC" ]]
  [[ "${lines[8]}" == "CCCCCCCCCCCC" ]]
}
@test "MSF digit-leading ID and indented header" {
  run -0 bash -c "printf '  foo.msf  MSF: 10  Type: P  Check: 1 ..\n//\n        1        10\n12AH_CLOS4  MTCRAQLIAV\n' | $exe -n -"
  [[ "${lines[0]}" == ">12AH_CLOS4" ]]
  [[ "${lines[1]}" == "MTCRAQLIAV" ]]
}
@test "MMCIF fallback when _can is ?" {
  run -0 bash -c "printf 'data_TEST\n_entity_poly.entity_id 1\n_entity_poly.type polypeptide(L)\n_entity_poly.pdbx_seq_one_letter_code_can ?\n_entity_poly.pdbx_seq_one_letter_code MVLSPADKTNVK\n_entity_poly.pdbx_strand_id A\n' | $exe -n -"
  [[ "${lines[0]}" == ">TEST-A" ]]
  [[ "${lines[1]}" == "MVLSPADKTNVK" ]]
}
@test "MMCIF quote boundary in loop_ row" {
  run -0 bash -c "printf \"data_TEST\nloop_\n_entity_poly.entity_id\n_entity_poly.type\n_entity_poly.pdbx_seq_one_letter_code_can\n_entity_poly.pdbx_strand_id\n1 5'-end ACGTACGT A\n#\n\" | $exe -"
  [[ "${lines[0]}" == ">TEST-A" ]]
  [[ "${lines[1]}" == "ACGTACGT" ]]
}
@test "NEXUS multi-line comments" {
  run -0 bash -c "printf '#NEXUS\n[\nMATRIX\nfake ACGT\n]\nBEGIN DATA;\nMATRIX\n[\ncommented_taxon TTTT\n]\nt1 ACGT\n;\nEND;\n' | $exe -"
  [[ "${lines[0]}" == ">t1" ]]
  [[ "${lines[1]}" == "ACGT" ]]
  [[ ! "$output" =~ "fake" ]]
  [[ ! "$output" =~ "commented_taxon" ]]
}
@test "SAM reverse-complement IUPAC codes" {
  run -0 bash -c "printf '@HD\tVN:1.6\nr1\t16\tchr1\t1\t60\t8M\t*\t0\t0\tRYKMBDHV\tIIIIIIII\n' | $exe -"
  [[ "${lines[0]}" == ">r1" ]]
  [[ "${lines[1]}" == "BDHVKMRY" ]]
}
@test "CRLF PHYLIP" {
  run -0 bash -c "sed 's/\$/\r/' test.phy | $exe -"
  [[ "${lines[0]}" == ">seqA" ]]
  [[ "$output" =~ "TTGGAACCTTGG" ]]
}
@test "CRLF EMBL" {
  run -0 bash -c "sed 's/\$/\r/' test.embl | $exe -"
  [[ "${lines[0]}" == ">K02675" ]]
  [[ ! "${lines[1]}" =~ [0-9] ]]
}
@test "CLUSTAL CRLF and 2-word header" {
  run -0 bash -c "printf 'CLUSTAL multiple\r\n\r\ngene1  ACGT\r\n' | $exe -"
  [[ "${lines[0]}" == ">gene1" ]]
  [[ "${lines[1]}" == "ACGT" ]]
  [[ ! "$output" =~ "CLUSTAL" ]]
}
@test "FASTQ trailing blank lines" {
  run -0 bash -c "printf '@r1\nACGT\n+\nIIII\n\n\n' | $exe -"
  [[ "${#lines[@]}" -eq 2 ]]
  [[ "${lines[0]}" == ">r1" ]]
  [[ "${lines[1]}" == "ACGT" ]]
}
@test "FASTA missing trailing newline across files" {
  run -0 bash -c "tmp1=\$(mktemp) && tmp2=\$(mktemp) && trap 'rm -f \"\$tmp1\" \"\$tmp2\"' EXIT && printf '>s1\nACGT' > \"\$tmp1\" && printf '>s2\nTGCA\n' > \"\$tmp2\" && $exe \"\$tmp1\" \"\$tmp2\""
  [[ "${lines[0]}" == ">s1" ]]
  [[ "${lines[1]}" == "ACGT" ]]
  [[ "${lines[2]}" == ">s2" ]]
  [[ "${lines[3]}" == "TGCA" ]]
}
@test "GenBank blank ORIGIN line and CONTIG-only record" {
  run -0 bash -c "printf 'LOCUS       EMPTY 10 bp DNA\nCONTIG      join(1..10)\n//\nLOCUS       GOOD 10 bp DNA\nORIGIN\n        1 acgtacgtac\n\n//\n' | $exe -"
  [[ "${#lines[@]}" -eq 2 ]]
  [[ "${lines[0]}" == ">GOOD" ]]
  [[ "${lines[1]}" == "acgtacgtac" ]]
  [[ ! "$output" =~ "substr" ]]
}
@test "PDB SEQRES blank chain ID" {
  run -0 bash -c "printf 'HEADER    TEST                                    01-JAN-26   1TST\nSEQRES   1      3  ALA GLY VAL\n' | $exe -"
  [[ "${lines[0]}" == ">1TST-A" ]]
  [[ "${lines[1]}" == "AGV" ]]
}
@test "MMCIF modified residues in fallback sequence" {
  run -0 bash -c "printf 'data_TEST\n_entity_poly.entity_id 1\n_entity_poly.type polypeptide(L)\n_entity_poly.pdbx_seq_one_letter_code_can ?\n_entity_poly.pdbx_seq_one_letter_code (MSE)VLS(SEC)PAD\n_entity_poly.pdbx_strand_id A\n' | $exe -"
  [[ "${lines[0]}" == ">TEST-A" ]]
  [[ "${lines[1]}" == "XVLSUPAD" ]]
}
