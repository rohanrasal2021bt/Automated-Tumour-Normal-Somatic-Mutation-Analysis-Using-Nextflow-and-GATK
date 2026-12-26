include { FILTER_MUTECT_CALLS } from './modules/filtermutectcalls'
include { CALCULATE_CONTAMINATION } from './modules/calculatecontamination'
include { GET_PILEUP_SUMMARIES } from './modules/getpileupsummaries'

params.recal_dir = "${projectDir}/results/bqsr"
params.reference_dir = "${projectDir}/data/reference"
params.somatic_ref_dir = "${projectDir}/data/reference/somatic"
params.somatic_results_dir = "${projectDir}/results/somatic"

params.reference = "${params.reference_dir}/Homo_sapiens_assembly38.fasta"
params.reference_fai = "${params.reference}.fai"
params.reference_dict = "${params.reference_dir}/Homo_sapiens_assembly38.dict"

params.gnomad = "${params.somatic_ref_dir}/small_exac_common_3.hg38.vcf.gz"
params.gnomad_tbi = "${params.gnomad}.tbi"

params.tumor_sample = "HCC1395"

workflow {

    tumor_bam = file("${params.recal_dir}/${params.tumor_sample}.recalibrated.bam")
    tumor_bai = file("${params.recal_dir}/${params.tumor_sample}.recalibrated.bai")

    mutect_vcf = file("${params.somatic_results_dir}/${params.tumor_sample}.somatic.vcf.gz")
    mutect_tbi = file("${mutect_vcf}.tbi")
    mutect_stats = file("${mutect_vcf}.stats")

    required_files = [
        tumor_bam,
        tumor_bai,
        file(params.reference),
        file(params.reference_fai),
        file(params.reference_dict),
        file(params.gnomad),
        file(params.gnomad_tbi),
        mutect_vcf,
        mutect_tbi,
        mutect_stats
    ]

    required_files.each { f ->
        if (!f.exists()) {
            error "Required input file missing: ${f}"
        }
    }

    pileup_input_ch = Channel.of(
        tuple(params.tumor_sample, tumor_bam, tumor_bai)
    )

    reference_ch = Channel.value(file(params.reference))
    reference_fai_ch = Channel.value(file(params.reference_fai))
    reference_dict_ch = Channel.value(file(params.reference_dict))
    gnomad_ch = Channel.value(file(params.gnomad))
    gnomad_tbi_ch = Channel.value(file(params.gnomad_tbi))

    GET_PILEUP_SUMMARIES(
        pileup_input_ch,
        reference_ch,
        reference_fai_ch,
        reference_dict_ch,
        gnomad_ch,
        gnomad_tbi_ch
    )

    pileups_ch = GET_PILEUP_SUMMARIES.out

    CALCULATE_CONTAMINATION(pileups_ch)

    contamination_ch = CALCULATE_CONTAMINATION.out.map { sample, table, segments ->
        tuple(sample, table)
    }

    mutect_input_ch = Channel.of(
        tuple(
            params.tumor_sample,
            mutect_vcf,
            mutect_tbi,
            mutect_stats
        )
    )

    filter_input_ch = mutect_input_ch
        .join(contamination_ch, by: 0)
        .map { sample, vcf, vcf_index, stats, contamination ->
            tuple(sample, vcf, vcf_index, stats, contamination)
        }

    FILTER_MUTECT_CALLS(
        filter_input_ch,
        reference_ch,
        reference_fai_ch,
        reference_dict_ch
    )
}
