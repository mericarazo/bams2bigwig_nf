// Results are NOT published: they are only used as input for MultiQC.
process FASTQC {
    tag "$sample"

    input:
    tuple val(sample), path(bam)

    output:
    path "${sample}_fastqc.zip",  emit: zip
    path "${sample}_fastqc.html", emit: html

    script:
    """
    fastqc \\
        --format bam \\
        --threads ${task.cpus} \\
        --outdir . \\
        ${bam}
    """
}
