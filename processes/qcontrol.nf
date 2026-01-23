process qcontrol {
    conda 'bioconda::trimmomatic'
    publishDir 'results/qcontrol'
    tag "$sid"
    memory '2 GB'

    input:
    tuple val(sid), path(reads)
    
    output:
    tuple val(sid), path("${sid}_R1_paired.fq"), path("${sid}_R2_paired.fq")
    
    script:
    """
    trimmomatic PE \
        ${reads[0]} \
        ${reads[1]}\
        "${sid}_R1_paired.fq" "${sid}_R1_unpaired.fq"\
        "${sid}_R2_paired.fq" "${sid}_R1_unpaired.fq"\
        ILLUMINACLIP:TruSeq3-PE.fa:2:30:10 \
        LEADING:3 \
        TRAILING:3 \
        SLIDINGWINDOW:4:20 \
        MINLEN:50  
    """

}

