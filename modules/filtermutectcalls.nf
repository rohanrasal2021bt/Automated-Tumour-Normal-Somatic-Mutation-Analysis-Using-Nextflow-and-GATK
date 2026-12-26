
process FILTER_MUTECT_CALLS {

    tag "$sample"

    cpus 4
    memory '16 GB'

    publishDir "${projectDir}/results/somatic", mode: 'copy'

    input:
    tuple val(sample),
          path(vcf),
          path(vcf_index),
          path(stats),
          path(contamination)

    path reference
    path reference_fai
    path reference_dict

    output:
    tuple val(sample),
          path("${sample}.filtered.vcf.gz"),
          path("${sample}.filtered.vcf.gz.tbi")

    script:
    """
    gatk FilterMutectCalls \
        -R ${reference} \
        -V ${vcf} \
        --stats ${stats} \
        --contamination-table ${contamination} \
        --create-output-variant-index true \
        -O ${sample}.filtered.vcf.gz
    """
}

