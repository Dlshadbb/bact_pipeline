process FASTQC {
    tag "$sample_id"
    container 'biocontainers/fastqc:v0.11.9_cv8'
    publishDir "${params.outdir}/qc/fastqc", mode: 'copy'

    input:
    tuple val(sample_id), path(reads)

    output:
    path "*.zip", emit: zip

    script:
    """
    fastqc ${reads}
    """
}

process MULTIQC {
    container 'staphb/multiqc:latest'
    publishDir "${params.outdir}/qc/multiqc", mode: 'copy'

    input:
    path qc_files

    output:
    path "multiqc_report.html"

    script:
    """
    multiqc .
    """
}