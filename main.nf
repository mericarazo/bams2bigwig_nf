#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

/*
 * bams2bigwigs: BAM -> CPM-normalised bigWig (deepTools bamCoverage)
 *               + FastQC on the BAMs, summarised with MultiQC
 *
 * Usage:
 *   nextflow run main.nf -profile standard --bam_dir data/ --bin_size 10 --outdir results
 *
 * Each BAM must be coordinate-sorted and have an index (.bai) next to it.
 */

include { BAM_COVERAGE } from './modules/bamCoverage.nf'
include { FASTQC       } from './modules/fastqc.nf'
include { MULTIQC      } from './modules/multiqc.nf'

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

    FASTQC(bam_ch.map { sample, bam, bai -> tuple(sample, bam) })

    MULTIQC(FASTQC.out.zip.collect())
}
