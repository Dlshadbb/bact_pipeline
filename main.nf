
nextflow.enable.dsl=2

// Import Existing Modules
include { FASTQC; MULTIQC } from './modules/qc.nf'
include { SPADES }          from './modules/assembly.nf'
include { PROKKA }          from './modules/annotation.nf'
include { ROARY; FASTTREE } from './modules/phylogeny.nf'

// Import New ABRicate Modules
include { ABRICATE_CARD; ABRICATE_VFDB; ABRICATE_PLASMID; ABRICATE_SUMMARY } from './modules/abricate.nf'

workflow {
    read_ch = Channel.fromFilePairs(params.input, checkIfExists: true)

    // Upstream core processes
    FASTQC(read_ch)
    MULTIQC(FASTQC.out.zip.collect())
    SPADES(read_ch)
    PROKKA(SPADES.out.assembly)
    ROARY(PROKKA.out.gff.collect())
    FASTTREE(ROARY.out.alignment)

    // =================================================================
    // NEW: AMR, VIRULENCE & PLASMID SCREENING PATHWAYS
    // =================================================================
    
    // Pass the assembly assemblies tuple [sample_id, fasta] into the screens
    ABRICATE_CARD(SPADES.out.assembly)
    ABRICATE_VFDB(SPADES.out.assembly)
    ABRICATE_PLASMID(SPADES.out.assembly)

    // Collect all individual reports to create the final cohort summaries
    ABRICATE_SUMMARY(
        ABRICATE_CARD.out.report.collect(),
        ABRICATE_VFDB.out.report.collect(),
        ABRICATE_PLASMID.out.report.collect()
    )
}


