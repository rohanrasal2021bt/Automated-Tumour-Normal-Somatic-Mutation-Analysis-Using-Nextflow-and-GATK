
process CALCULATE_CONTAMINATION {

    tag "$sample"

    cpus 2
    memory '8 GB'

    publishDir "${projectDir}/results/somatic", mode: 'copy'

    input:
    tuple val(sample), path(pileups)

    output:
    tuple val(sample),
          path("${sample}.contamination.table"),
          path("${sample}.contamination.segments.table")

    script:
    """
    gatk CalculateContamination \
        -I ${pileups} \
        -O ${sample}.contamination.table \
        --tumor-segmentation ${sample}.contamination.segments.table
    """
}

