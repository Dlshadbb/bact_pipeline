# Automated Bacterial Genomics Pipeline

A reproducible, containerized Nextflow (DSL2) workflow for:
- Quality Control (FastQC, MultiQC)
- *De Novo* Assembly (SPAdes)
- Annotation (Prokka)
- Pangenomics & Phylogeny (Roary, FastTree)
- Molecular Surveillance (ABRicate screening for CARD, VFDB, and PlasmidFinder)

## How to Run
```bash
nextflow run main.nf -profile docker# bact_pipeline
