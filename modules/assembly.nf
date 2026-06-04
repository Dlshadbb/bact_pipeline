process SPADES {
    tag "$sample_id"
    container 'staphb/spades:latest'
    publishDir "${params.outdir}/assembly", mode: 'copy'

    input:
    tuple val(sample_id), path(reads)

    output:
    tuple val(sample_id), path("${sample_id}_scaffolds.fasta"), emit: assembly

    script:
    """
    spades.py -1 ${reads[0]} -2 ${reads[1]} -o . --careful
    mv scaffolds.fasta ${sample_id}_scaffolds.fasta
    """
}


