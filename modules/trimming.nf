process FASTP {
    tag "$sample_id"
    container 'staphb/fastp:latest'
    publishDir "${params.outdir}/qc/fastp", mode: 'copy', pattern: '*.{html,json}'

    input:
    tuple val(sample_id), path(reads)

    output:
    tuple val(sample_id), path("${sample_id}_trimmed_R1.fastq.gz"), path("${sample_id}_trimmed_R2.fastq.gz"), emit: trimmed_reads
    path "${sample_id}_fastp.html", emit: html
    path "${sample_id}_fastp.json", emit: json

    script:
    """
    fastp \\
      -i ${reads[0]} -I ${reads[1]} \\
      -o ${sample_id}_trimmed_R1.fastq.gz -O ${sample_id}_trimmed_R2.fastq.gz \\
      --html ${sample_id}_fastp.html \\
      --json ${sample_id}_fastp.json \\
      --qualified_quality_phred 20 \\
      --length_required 50 \\
      --thread ${task.cpus}
    """
}
