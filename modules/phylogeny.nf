process ROARY {
    container 'staphb/roary:latest'
    publishDir "${params.outdir}/phylogeny/pangenome", mode: 'copy'

    input:
    path gff_files

    output:
    path "roary_output/*"
    path "roary_output/core_gene_alignment.aln", emit: alignment  // Ensure 'emit: alignment' is here
    path "roary_output/*.newick", emit: pangenome_tree, optional: true

    script:
    """
    roary -f ./roary_output -e -mafft -p ${task.cpus} *.gff
    """
}




process FASTTREE {
    container 'staphb/fasttree:latest'
    publishDir "${params.outdir}/phylogeny/trees", mode: 'copy'

    input:
    path alignment

    output:
    path "core_genome_tree.nwk"

    script:
    """
    FastTree -nt -gtr ${alignment} > core_genome_tree.nwk
    """
}
