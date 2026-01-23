process refindex {
    conda 'bioconda::bowtie2'
    publishDir 'results/refindex', mode: 'copy'
    tag "${reference.simpleName}"

    input:
    path reference

    output:
    tuple path(reference),
          path("${reference.simpleName}*.bt2*"),
          val(reference.simpleName)

    script:
    """
    bowtie2-build ${reference} ${reference.simpleName}
    """
}
