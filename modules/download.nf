
process DOWNLOAD_FASTQ {

    publishDir "${projectDir}/data/raw", mode: 'copy'

    input:
    path samplesheet

    output:
    path "*.fastq.gz"

    script:
    """
    tail -n +2 ${samplesheet} | while IFS=, read -r sample role run_accession library_name fastq_1 fastq_2
    do
        echo "Downloading \$sample"

        wget "\$fastq_1" -O "\${run_accession}_1.fastq.gz"

        wget "\$fastq_2" -O "\${run_accession}_2.fastq.gz"

        echo "Completed \$sample"
    done
    """
}

