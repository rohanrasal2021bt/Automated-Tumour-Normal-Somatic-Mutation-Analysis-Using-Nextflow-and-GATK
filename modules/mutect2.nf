process MUTECT2 {

    tag "$tumor_sample"

    cpus 8
    memory '32 GB'

    publishDir "${projectDir}/results/somatic", mode: 'copy'

    input:
    tuple val(tumor_sample), path(tumor_bam), path(tumor_bai),
          val(normal_sample), path(normal_bam), path(normal_bai)

    path reference
    path reference_fai
    path reference_dict

    path gnomad
    path gnomad_tbi

    path pon
    path pon_tbi

    output:
    tuple val(tumor_sample),
          path("${tumor_sample}.somatic.vcf.gz"),
          path("${tumor_sample}.somatic.vcf.gz.tbi"),
          path("${tumor_sample}.somatic.vcf.gz.stats")

    script:
    """
    gatk Mutect2 \
        -R ${reference} \
        -I ${tumor_bam} \
        -I ${normal_bam} \
        -normal ${normal_sample} \
        --germline-resource ${gnomad} \
        --panel-of-normals ${pon} \
        --native-pair-hmm-threads ${task.cpus} \
        --create-output-variant-index true \
        -O ${tumor_sample}.somatic.vcf.gz
    """
}
