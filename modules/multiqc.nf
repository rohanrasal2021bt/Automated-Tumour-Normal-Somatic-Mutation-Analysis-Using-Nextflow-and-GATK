
process MULTIQC {

    publishDir "${projectDir}/results/qc/multiqc", mode: 'copy'

    input:
    path reports

    output:
    path "multiqc_results"

    script:
    """
    multiqc . -o multiqc_results
    """
}

