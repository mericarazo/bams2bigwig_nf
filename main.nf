#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

/*
 * bams2bigwigs: BAM -> CPM-normalised bigWig with deepTools bamCoverage
 *
 * Usage:
 *   nextflow run main.nf -profile standard --bam_dir data/ --bin_size 10 --outdir results
 *
 * Each BAM must be coordinate-sorted and have an index (.bai) next to it.
 */

params.bam_dir  = null
params.bin_size = 10
params.outdir   = 'results'

process BAM_COVERAGE {
    tag "$sample"
    publishDir "${params.outdir}/", mode: 'copy'

    input:
    tuple val(sample), path(bam), path(bai)

    output:
    tuple val(sample), path("${sample}.cpm.bw")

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

workflow {
    if (!params.bam_dir) {
        error "Please provide an input directory with --bam_dir"
    }

    Channel
        .fromPath("${params.bam_dir}/*.bam", checkIfExists: true)
        .map { bam ->
            def bai1 = file("${bam}.bai")
            def bai2 = file("${bam.toString().replaceAll(/\.bam$/, '')}.bai")
            def bai  = bai1.exists() ? bai1 : bai2
            if (!bai.exists()) {
                error "No index found for ${bam.name} (expected ${bam.name}.bai)"
            }
            tuple(bam.baseName, bam, bai)
        }
        .set { bam_ch }

    BAM_COVERAGE(bam_ch)
}
