process BASE_RECALIBRATOR {

    tag "$sample"

    cpus 4
    memory '12 GB'

    publishDir "${projectDir}/results/bqsr", mode: 'copy'

    input:
    tuple val(sample), val(role), path(bam), path(bai)
    val reference
    val dbsnp
    val mills

    output:
    tuple val(sample), val(role),
          path("${sample}.recal.table")

    script:
    """
    gatk BaseRecalibrator \
        -R ${reference} \
        -I ${bam} \
        --known-sites ${dbsnp} \
        --known-sites ${mills} \
        -O ${sample}.recal.table
    """
}

