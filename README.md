# bams2bigwigs

A small Nextflow pipeline that converts BAM files into CPM-normalised bigWig coverage tracks using [deepTools](https://deeptools.readthedocs.io/) `bamCoverage`. It can be run from the command line or imported into EPI2ME.

For each BAM it runs:

```bash
bamCoverage -b <sample>.bam -o <sample>.cpm.bw --normalizeUsing CPM --binSize <bin_size>
```

## Requirements

- [Nextflow](https://www.nextflow.io/) >= 23.04.0
- Docker (default) or Singularity/Apptainer
- Container image: `getwilds/deeptools:latest`, pulled automatically. To pull it manually: `docker pull getwilds/deeptools:latest`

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
```

## Running in EPI2ME

1. Put `main.nf`, `nextflow.config`, `nextflow_schema.json` (and this README) in one folder.
2. In EPI2ME, choose **Import workflow** and select that folder as a local path.
3. Set the input directory and, if needed, the output directory and bin size, then launch.

`nextflow_schema.json` defines the parameters shown in the EPI2ME launcher.

## Configuration

Resources and the container are set per process in `nextflow.config`:

```groovy
process {
    withName: 'BAM_COVERAGE' {
        container = 'getwilds/deeptools:latest'
        cpus   = 4
        memory = '8 GB'
    }
}
```

Adjust `cpus` and `memory` to your machine. `cpus` is also passed to `bamCoverage --numberOfProcessors`. For reproducible runs, pin a specific image tag instead of `latest`.

## Files

- `main.nf`: workflow and `BAM_COVERAGE` process
- `nextflow.config`: manifest, profiles, resources and container
- `nextflow_schema.json`: parameter schema for EPI2ME and `nf-core`-style launchers
