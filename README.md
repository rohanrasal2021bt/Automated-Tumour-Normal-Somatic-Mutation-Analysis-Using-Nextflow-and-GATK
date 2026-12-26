# Automated Tumour-Normal Somatic Mutation Analysis Using Nextflow and GATK

Nextflow DSL2 source code and documentation for a tumour-normal paired whole-exome sequencing (WES) analysis of the HCC1395 breast-cancer cell-line pair. The project uses GATK-based preprocessing and somatic variant analysis modules, with a currently executable Nextflow entry point for contamination estimation and contamination-aware Mutect2 filtering.

> **Scope note:** this repository contains source code and public metadata only. FASTQ files, reference resources, BAM/BAI files, VCFs, Nextflow work directories, and generated results are intentionally excluded.

## Project overview

The scientific objective is to identify candidate somatic variants in the HCC1395 tumour sample relative to its matched normal, HCC1395BL, using paired WES data aligned to GRCh38/hg38. The analysis includes quality control, read preprocessing, alignment, duplicate marking, base-quality score recalibration (BQSR), Mutect2 calling, contamination estimation, variant filtering, and downstream functional annotation.

These are **candidate somatic variants**. They are not experimentally validated mutations, and this project does not claim discovery of novel cancer drivers.

## Samples

| Sample | Role | Run accession | Library |
|---|---|---|---|
| HCC1395BL | Matched normal | SRR7890880 | WES_FD_N_1 |
| HCC1395 | Tumour | SRR7890879 | WES_FD_T_1 |

The samplesheet is derived from public ENA/SRA metadata and is available at `data/metadata/samplesheet.csv`.

## Workflow architecture and implementation status

The diagram shows the intended scientific order of the analysis. Green nodes are the stages currently invoked by `main.nf`; blue nodes are implemented as Nextflow modules but are **not** currently connected to `main.nf`; orange nodes were performed separately and are not implemented as Nextflow processes in this repository.

```mermaid
flowchart TD
    A[FASTQ acquisition\nmodule available, not invoked] --> B[FastQC\nmodule available, not invoked]
    B --> C[fastp trimming\nmodule available, not invoked]
    B --> D[MultiQC\nmodule available, not invoked]
    C --> E[BWA-MEM alignment and SAMtools sort/index\nmodule available, not invoked]
    E --> F[GATK MarkDuplicates\nmodule available, not invoked]
    F --> G[GATK BaseRecalibrator\nmodule available, not invoked]
    G --> H[GATK ApplyBQSR\nmodule available, not invoked]
    H --> I[GATK Mutect2, tumour-normal paired calling\nmodule available, not invoked]
    H --> J[GetPileupSummaries\ninvoked by main.nf]
    J --> K[CalculateContamination\ninvoked by main.nf]
    I --> L[FilterMutectCalls\ninvoked by main.nf]
    K --> L
    L --> M[SelectVariants: PASS-only extraction\nstandalone post-processing]
    M --> N[SnpEff annotation with GRCh38.115\nstandalone post-processing]
    N --> O[High-impact extraction and consequence summary\nstandalone post-processing]

    classDef wired fill:#d1fae5,stroke:#047857,color:#064e3b;
    classDef available fill:#dbeafe,stroke:#1d4ed8,color:#172554;
    classDef standalone fill:#ffedd5,stroke:#c2410c,color:#7c2d12;
    class J,K,L wired;
    class A,B,C,D,E,F,G,H,I available;
    class M,N,O standalone;
```

### What `main.nf` currently executes

`main.nf` starts from files already present on disk; it does not begin from FASTQ files. It validates and consumes the following project-relative inputs:

- `results/bqsr/HCC1395.recalibrated.bam` and its BAI index;
- `results/somatic/HCC1395.somatic.vcf.gz`, its index, and Mutect2 statistics file;
- a GRCh38 FASTA, FASTA index, and sequence dictionary;
- `small_exac_common_3.hg38.vcf.gz` and its index.

It then executes `GET_PILEUP_SUMMARIES`, `CALCULATE_CONTAMINATION`, and `FILTER_MUTECT_CALLS`. The currently tracked entry point therefore represents the downstream contamination and filtering portion of the larger analysis, not an end-to-end FASTQ-to-annotation workflow.

## Pipeline modules

| Stage | Tool(s) | Source file | Status |
|---|---|---|---|
| FASTQ download | `wget` | `modules/download.nf` | Module available; not called by `main.nf` |
| Read QC | FastQC | `modules/fastqc.nf` | Module available; not called by `main.nf` |
| Trimming | fastp | `modules/trimming.nf` | Module available; not called by `main.nf` |
| QC aggregation | MultiQC | `modules/multiqc.nf` | Module available; not called by `main.nf` |
| Alignment and indexing | BWA-MEM, SAMtools | `modules/alignment.nf` | Module available; not called by `main.nf` |
| Duplicate marking | GATK MarkDuplicates | `modules/markduplicates.nf` | Module available; not called by `main.nf` |
| BQSR model | GATK BaseRecalibrator | `modules/baserecalibrator.nf` | Module available; not called by `main.nf` |
| BQSR application | GATK ApplyBQSR | `modules/applybqsr.nf` | Module available; not called by `main.nf` |
| Somatic calling | GATK Mutect2 | `modules/mutect2.nf` | Module available; not called by `main.nf` |
| Pileup summaries | GATK GetPileupSummaries | `modules/getpileupsummaries.nf` | Invoked by `main.nf` |
| Contamination estimate | GATK CalculateContamination | `modules/calculatecontamination.nf` | Invoked by `main.nf` |
| Somatic filtering | GATK FilterMutectCalls | `modules/filtermutectcalls.nf` | Invoked by `main.nf` |

## Repository layout

```text
.
├── data/
│   └── metadata/
│       └── samplesheet.csv       # Public sample metadata
├── modules/                      # Nextflow process definitions
├── main.nf                       # Current downstream workflow entry point
├── nextflow.config               # Enables DSL2
├── download_fastq.sh             # Standalone aria2c download helper
├── fastq_urls.txt                # Public ENA FASTQ URLs
├── sra_runinfo.csv               # Public SRA run metadata
├── samplesheet.csv               # Duplicate of metadata samplesheet
└── .gitignore
```

The `bin/`, `conf/`, `docs/`, and `workflows/` directories are currently empty. `modules/local/` and `modules/work/` are also empty.

## Software requirements

The source files reference the following software:

- Nextflow with DSL2 enabled
- Java, required by Nextflow and GATK
- BWA-MEM
- SAMtools
- FastQC
- fastp
- MultiQC
- GATK
- wget or aria2c for FASTQ retrieval

SnpEff was used for the reported downstream annotation, but no SnpEff command or Nextflow module is currently tracked in this repository.

The `FASTP` process declares the container image `staphb/fastp:latest`. Other processes currently assume their command-line tools are available in the execution environment. There is no Conda environment, container definition for the full workflow, or execution profile in the current source tree.

## Reference resources

The repository does not distribute large reference resources. The current `main.nf` expects these paths under `data/reference/`:

```text
data/reference/Homo_sapiens_assembly38.fasta
data/reference/Homo_sapiens_assembly38.fasta.fai
data/reference/Homo_sapiens_assembly38.dict
data/reference/somatic/small_exac_common_3.hg38.vcf.gz
data/reference/somatic/small_exac_common_3.hg38.vcf.gz.tbi
```

The Mutect2 module additionally declares a germline-resource VCF and a panel-of-normals (PoN) VCF as inputs. The BQSR module declares dbSNP and Mills known-sites resources as inputs. Their acquisition and parameterization are not yet automated by `main.nf` or `nextflow.config`.

## Samplesheet format

The public samplesheet uses the following columns:

```csv
sample,role,run_accession,library_name,fastq_1,fastq_2
```

It identifies each sample, its tumour/normal role, ENA/SRA run accession, library name, and paired FASTQ URLs. Do not add local server paths, credentials, or restricted sample data to this file.

## Running the current Nextflow entry point

After making the required tools and reference resources available, run the tracked entry point from the project root:

```bash
nextflow run main.nf
```

This command runs only the downstream stages wired into `main.nf`. It will stop with a missing-input error unless the recalibrated tumour BAM, pre-existing Mutect2 files, reference FASTA resources, and population-resource VCF listed above are present at the expected paths.

The standalone `download_fastq.sh` uses `aria2c` and expects `data/metadata/fastq_urls.txt`; the tracked URL file is currently located at the repository root as `fastq_urls.txt`. This path mismatch must be resolved before relying on that helper script.

## Expected outputs from the current entry point

The three integrated processes publish outputs to `results/somatic/`:

```text
HCC1395.pileups.table
HCC1395.contamination.table
HCC1395.contamination.segments.table
HCC1395.filtered.vcf.gz
HCC1395.filtered.vcf.gz.tbi
```

The other module files declare their own QC, trimming, alignment, duplicate-marking, BQSR, and Mutect2 outputs, but those files are produced only if the modules are incorporated into a workflow.

## Results and interpretation

The completed HCC1395/HCC1395BL paired WES analysis produced the following reported results:

| Measurement | Result |
|---|---:|
| Mutect2 candidate variant records | 8,822 |
| Estimated tumour contamination | approximately 0.256% |
| PASS-only variants after filtering | 2,236 |
| PASS variants annotated with SnpEff GRCh38.115 | 2,236 |

Preliminary transcript-level annotations include missense, synonymous, frameshift, and stop-gained consequences. A preliminary high-impact annotation table was also generated.

Interpret these findings carefully:

- one genomic variant can have multiple transcript-level annotations;
- a `HIGH` predicted impact does not by itself establish a cancer-driver event; and
- the candidates require appropriate biological and/or orthogonal validation before clinical or experimental conclusions.

## Limitations

- The checked-in `main.nf` is not an end-to-end pipeline; it begins after BQSR and Mutect2 calling.
- FASTQ-to-BQSR and Mutect2 processes are modularized but not orchestrated by the current entry point.
- SelectVariants, SnpEff annotation, high-impact extraction, and consequence summaries are not represented as tracked Nextflow modules.
- `nextflow.config` does not yet provide local, HPC, cloud, Conda, or full-container execution profiles.
- No small test dataset or automated workflow test is included.

## Future improvements

- Connect the existing modules into a parameterized end-to-end DSL2 workflow.
- Add an explicit paired tumour-normal channel and parameterized sample selection.
- Add configuration for known-sites resources, germline resource, PoN, and reference locations.
- Add a Nextflow SnpEff annotation module and downstream reporting steps.
- Add reproducible Conda, Docker, or Singularity environment definitions.
- Add test data, workflow validation, and local/HPC execution profiles.

## Acknowledgements and references

- [Nextflow](https://www.nextflow.io/)
- [GATK Mutect2 documentation](https://gatk.broadinstitute.org/hc/en-us/articles/360037593851-Mutect2)
- [SnpEff](https://pcingola.github.io/SnpEff/)
- Public HCC1395/HCC1395BL WES metadata: BioProject `PRJNA489865`, runs `SRR7890879` and `SRR7890880`
