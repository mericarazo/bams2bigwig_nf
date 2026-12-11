process BAM_COVERAGE {
    tag "$sample"
    publishDir "${params.outdir}/bigwig", mode: 'copy'

    input:
    tuple val(sample), path(bam), path(bai)

    output:
    tuple val(sample), path("${sample}.cpm.bw"), emit: bigwig

    script:
    """
    bamCoverage \\
        -b ${bam} \\
        -o ${sample}.cpm.bw \\
        --normalizeUsing CPM \\
        --binSize ${params.bin_size} \\
        --numberOfProcessors ${task.cpus}
    """
}
