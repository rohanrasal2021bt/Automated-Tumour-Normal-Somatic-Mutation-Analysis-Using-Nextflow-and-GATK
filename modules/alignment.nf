
process BWA_MEM {

    tag "$sample"

    cpus 10
    maxForks 2

    publishDir "${projectDir}/results/alignment", mode: 'copy'

    input:
    tuple val(sample), val(role), val(library), path(read1), path(read2)
    path reference
    path bwa_indexes

    output:
    tuple val(sample), val(role),
          path("${sample}.sorted.bam"),
          path("${sample}.sorted.bam.bai")

    script:
    """
    bwa mem -t 8 \
        -R '@RG\\tID:${sample}\\tSM:${sample}\\tLB:${library}\\tPL:ILLUMINA' \
        ${reference} ${read1} ${read2} |
    samtools sort -@ 2 -o ${sample}.sorted.bam -

    samtools index ${sample}.sorted.bam
    """
}

