
process FASTQC {

    tag "$sample"

    publishDir "${projectDir}/results/qc/fastqc", mode: 'copy'

    input:
    tuple val(sample), path(reads)

    output:
    tuple val(sample), path("*_fastqc.html"), path("*_fastqc.zip")

    script:
    """
    fastqc ${reads}
    """
}

