# bams2bigwigs

A small Nextflow pipeline that, for a folder of BAM files:

1. converts each BAM into a CPM-normalised bigWig track with [deepTools](https://deeptools.readthedocs.io/) `bamCoverage`,
2. runs [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/) on each BAM,
3. summarises all FastQC reports in a single [MultiQC](https://multiqc.info/) report.

It can be run from the command line or imported into EPI2ME. The bamCoverage command is:

```bash
bamCoverage -b <sample>.bam -o <sample>.cpm.bw --normalizeUsing CPM --binSize <bin_size>
```

## Requirements

- [Nextflow](https://www.nextflow.io/) >= 23.04.0
- Docker (default) or Singularity/Apptainer
- Container images, pulled automatically:
  - `getwilds/deeptools:latest` (bamCoverage)
  - `quay.io/biocontainers/fastqc:0.12.1--hdfd78af_0` (FastQC)
  - `ewels/multiqc:latest` (MultiQC)

## Input

A folder containing coordinate-sorted BAM files. Each BAM needs an index next to it, named either `sample.bam.bai` or `sample.bai`. The pipeline stops with an error if an index is missing.

## Parameters

| Parameter  | Type    | Default   | Description                                              |
|------------|---------|-----------|----------------------------------------------------------|
| `bam_dir`  | path    | (required)| Directory with the `*.bam` files and their `.bai` indexes |
| `outdir`   | path    | `results` | Directory where results are written                      |
| `bin_size` | integer | `10`      | Bin size in bp for the bigWig (`bamCoverage --binSize`)  |

## Usage

```bash
nextflow run main.nf -profile standard --bam_dir data/ --bin_size 10 --outdir results
```

### Profiles

| Profile       | Description                                      |
|---------------|--------------------------------------------------|
| `standard`    | Docker enabled (default, used by EPI2ME)         |
| `docker`      | Docker enabled                                   |
| `singularity` | Singularity/Apptainer enabled, with auto-mounts  |

## Output

```
results/
└── bigwig/
    ├── sampleA.cpm.bw
    └── sampleB.cpm.bw
└── multiqc/
    ├── multiqc_report.html
    └── multiqc_data/
```

FastQC results are not published; they are only used as input for MultiQC.

## Running in EPI2ME

1. Put `main.nf`, `nextflow.config`, `nextflow_schema.json`, the `modules/` folder (and this README) in one folder.
2. In EPI2ME, choose **Import workflow** and select that folder as a local path.
3. Set the input directory and, if needed, the output directory and bin size, then launch.

`nextflow_schema.json` defines the parameters shown in the EPI2ME launcher.

## Configuration

Containers and resources are set per process in `nextflow.config`:

```groovy
process {
    withName: 'BAM_COVERAGE' {
        container = 'getwilds/deeptools:latest'
        cpus   = 4
        memory = '8 GB'
    }
    withName: 'FASTQC' {
        container = 'quay.io/biocontainers/fastqc:0.12.1--hdfd78af_0'
        cpus   = 2
        memory = '4 GB'
    }
    withName: 'MULTIQC' {
        container = 'ewels/multiqc:latest'
        cpus   = 1
        memory = '4 GB'
    }
}
```

Adjust `cpus` and `memory` to your machine. For reproducible runs, pin a specific image tag instead of `latest`.

## Files

- `main.nf`: workflow
- `modules/bamCoverage.nf`: `BAM_COVERAGE` process
- `modules/fastqc.nf`: `FASTQC` process
- `modules/multiqc.nf`: `MULTIQC` process
- `nextflow.config`: manifest, profiles, resources and containers
- `nextflow_schema.json`: parameter schema for EPI2ME
