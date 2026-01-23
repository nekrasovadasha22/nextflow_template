process align {
    conda 'bioconda::bowtie2 bioconda::samtools'
    publishDir 'results/align', mode: 'copy'
    tag "$sid"

    input:
    tuple path(reference), path(bt2files), val(prefix)
    tuple val(sid), path(reads)

    output:
    tuple val(sid), path("${sid}.bam")

    script:
    """
    bowtie2 -x ${prefix} \
        -1 ${reads[0]} \
        -2 ${reads[1]} \
      | samtools view -bh \
      | samtools sort -o ${sid}.bam
    """
}
