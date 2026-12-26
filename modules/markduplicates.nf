process MARK_DUPLICATES {

    tag "$sample"

    cpus 4
    maxForks 2
    memory '16 GB'

    publishDir "${projectDir}/results/dedup", mode: 'copy'

    input:
    tuple val(sample), val(role), path(bam), path(bai)

    output:
    tuple val(sample), val(role),
          path("${sample}.dedup.bam"),
          path("${sample}.dedup.bai"),
          path("${sample}.duplicate_metrics.txt")

    script:
    """
    gatk MarkDuplicates \
        -I ${bam} \
        -O ${sample}.dedup.bam \
        -M ${sample}.duplicate_metrics.txt \
        --CREATE_INDEX true
    """
}
