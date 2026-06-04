nextflow.enable.dsl=2

// Import Modules
include { FASTQC; MULTIQC } from './modules/qc.nf'
include { FASTP }           from './modules/trimming.nf' // NEW
include { SPADES }          from './modules/assembly.nf'
include { PROKKA }          from './modules/annotation.nf'
include { ROARY; FASTTREE } from './modules/phylogeny.nf'
include { ABRICATE_CARD; ABRICATE_VFDB; ABRICATE_PLASMID; ABRICATE_SUMMARY } from './modules/abricate.nf'

workflow {
    read_ch = Channel.fromFilePairs(params.input, checkIfExists: true)

    // 1. Raw QC
    FASTQC(read_ch)

    // 2. Quality Filtering & Trimming (NEW)
    FASTP(read_ch)

    // 3. Assemble Contigs using Cleaned Reads
    // Note: We remap the fastp output tuple into the format SPAdes expects
    spades_input_ch = FASTP.out.trimmed_reads.map { sample_id, r1, r2 -> tuple(sample_id, list(r1, r2)) }
    SPADES(spades_input_ch)

    // 4. Downstream Analysis (Unchanged)
    PROKKA(SPADES.out.assembly)
    ROARY(PROKKA.out.gff.collect())
    FASTTREE(ROARY.out.alignment)

    ABRICATE_CARD(SPADES.out.assembly)
    ABRICATE_VFDB(SPADES.out.assembly)
    ABRICATE_PLASMID(SPADES.out.assembly)

    // MultiQC now monitors both raw FastQC and fastp summary files
    multiqc_inputs = FASTQC.out.zip.collect().mix(FASTP.out.json.collect())
    MULTIQC(multiqc_inputs)

    ABRICATE_SUMMARY(
        ABRICATE_CARD.out.report.collect(),
        ABRICATE_VFDB.out.report.collect(),
        ABRICATE_PLASMID.out.report.collect()
    )
}
