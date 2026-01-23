process fastqc {
    conda 'bioconda::fastqc'
    publishDir 'results/qcontrol', mode: 'copy'
    tag "$sid"
    memory '1 GB'

    input:
    tuple val(sid), path(reads)

    output:
    tuple val(sid),
          path("fastqc_out/*_fastqc.html"), emit: html
    tuple val(sid),
          path("fastqc_out/*_fastqc.zip"),  emit: zip

    script:
    """
    mkdir -p fastqc_out
    fastqc -t 10 -o fastqc_out ${reads[0]} ${reads[1]}
    """
}