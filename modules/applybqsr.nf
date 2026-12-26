
process APPLY_BQSR {

    tag "$sample"

    cpus 4
    memory '12 GB'

    publishDir "${projectDir}/results/bqsr", mode: 'copy'

    input:
    tuple val(sample), val(role), path(bam), path(bai), path(recal_table)
    path reference
    path reference_fai
    path reference_dict

    output:
    tuple val(sample), val(role),
          path("${sample}.recalibrated.bam"),
          path("${sample}.recalibrated.bai")

    script:
    """
    gatk ApplyBQSR \
        -R ${reference} \
        -I ${bam} \
        --bqsr-recal-file ${recal_table} \
        -O ${sample}.recalibrated.bam \
        --create-output-bam-index true
    """
}

