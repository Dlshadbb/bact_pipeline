process ABRICATE_CARD {
    tag "$sample_id"
    container 'staphb/abricate:latest'
    publishDir "${params.outdir}/amr_virulence/card", mode: 'copy'

    input:
    tuple val(sample_id), path(fasta)

    output:
    path "${sample_id}_card.tab", emit: report

    script:
    """
    abricate --db card ${fasta} > ${sample_id}_card.tab
    """
}

process ABRICATE_VFDB {
    tag "$sample_id"
    container 'staphb/abricate:latest'
    publishDir "${params.outdir}/amr_virulence/vfdb", mode: 'copy'

    input:
    tuple val(sample_id), path(fasta)

    output:
    path "${sample_id}_vfdb.tab", emit: report

    script:
    """
    abricate --db vfdb ${fasta} > ${sample_id}_vfdb.tab
    """
}

process ABRICATE_PLASMID {
    tag "$sample_id"
    container 'staphb/abricate:latest'
    publishDir "${params.outdir}/amr_virulence/plasmidfinder", mode: 'copy'

    input:
    tuple val(sample_id), path(fasta)

    output:
    path "${sample_id}_plasmid.tab", emit: report

    script:
    """
    abricate --db plasmidfinder ${fasta} > ${sample_id}_plasmid.tab
    """
}

process ABRICATE_SUMMARY {
    container 'staphb/abricate:latest'
    publishDir "${params.outdir}/amr_virulence/summary", mode: 'copy'

    input:
    path card_reports
    path vfdb_reports
    path plasmid_reports

    output:
    path "consolidated_amr_summary.txt"
    path "consolidated_virulence_summary.txt"
    path "consolidated_plasmid_summary.txt"

    script:
    """
    abricate --summary ${card_reports} > consolidated_amr_summary.txt
    abricate --summary ${vfdb_reports} > consolidated_virulence_summary.txt
    abricate --summary ${plasmid_reports} > consolidated_plasmid_summary.txt
    """
}
