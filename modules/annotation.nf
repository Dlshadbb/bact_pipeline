process PROKKA {
    tag "$sample_id"
    container 'staphb/prokka:latest'
    publishDir "${params.outdir}/annotation", mode: 'copy'

    input:
    tuple val(sample_id), path(fasta)

    output:
    path "${sample_id}/*.gff", emit: gff
    path "${sample_id}/*.faa", emit: protein_fasta

    script:
    """
    prokka --outdir ${sample_id} --prefix ${sample_id} ${fasta}
    """
}
