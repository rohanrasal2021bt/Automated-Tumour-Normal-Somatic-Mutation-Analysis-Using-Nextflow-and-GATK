process GET_PILEUP_SUMMARIES {

    tag "$sample"

    cpus 4
    memory '48 GB'
    beforeScript 'export JAVA_TOOL_OPTIONS="-Xmx40g"'

    publishDir "${projectDir}/results/somatic", mode: 'copy'

    input:
    tuple val(sample), path(bam), path(bai)

    path reference
    path reference_fai
    path reference_dict
    path gnomad
    path gnomad_tbi

    output:
    tuple val(sample), path("${sample}.pileups.table")

    script:
    """
    gatk GetPileupSummaries \
        -I ${bam} \
        -V ${gnomad} \
        -L ${gnomad} \
        -R ${reference} \
        -O ${sample}.pileups.table
    """
}
