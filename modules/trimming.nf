process FASTP {

    tag "$sample"

    container 'staphb/fastp:latest'

    publishDir "${projectDir}/results/trimmed", mode: 'copy'

    input:
    tuple val(sample), path(read1), path(read2)

    output:
    tuple val(sample),
          path("${sample}_R1.trimmed.fastq.gz"),
          path("${sample}_R2.trimmed.fastq.gz"),
          path("${sample}_fastp.html"),
          path("${sample}_fastp.json")

    script:
    """
    fastp \
        -i ${read1} \
        -I ${read2} \
        -o ${sample}_R1.trimmed.fastq.gz \
        -O ${sample}_R2.trimmed.fastq.gz \
        --detect_adapter_for_pe \
        --qualified_quality_phred 15 \
        --unqualified_percent_limit 40 \
        --n_base_limit 5 \
        --length_required 30 \
        --thread 4 \
        --html ${sample}_fastp.html \
        --json ${sample}_fastp.json
    """
}
