#!/usr/bin/env nextflow
include { refindex  } from './processes/refindex.nf'
include { qcontrol  } from './processes/qcontrol.nf'
include { align     } from './processes/align.nf'
include { faindex   } from './processes/faindex.nf'
include { bamindex  } from './processes/bamindex.nf'
include { varcall   } from './processes/varcall.nf'
include { flagstat  } from './processes/flagstat.nf'
include { bcfstats  } from './processes/bcfstats.nf'
include { report    } from './processes/report.nf'
include { fastqc    } from  './processes/fastqc.nf'


workflow refprepare {
    take:
    reference

    main:
    refindex(reference)
    faindex(reference)

    emit:
    bowtie2index = refindex.out
    faidx        = faindex.out
}

workflow align_varcall {
    take:
    reference
    bowtie2index
    faidx
    reads

    main:
    qcontrol(reads)
    trimmed_pairs = qcontrol.out.map { sid, r1, r2 -> tuple(sid, [r1, r2]) }
    fastqc(trimmed_pairs)

    align(
        bowtie2index,
        trimmed_pairs
    )

    bamindex(align.out)

    varcall(
        reference,
        align.out.join(bamindex.out),
        faidx
    )

    flagstat(align.out)
    bcfstats(varcall.out)

    report_inputs = fastqc.out.html.map{ sid, htmls -> htmls }
  .flatten()
  .mix( flagstat.out.map{ sid, f -> f } )
  .mix( bcfstats.out.map{ sid, f -> f } )
  .collect()

    report(report_inputs)

    emit:
    varcall = varcall.out
}

workflow {
    reads = channel.fromFilePairs(params.reads)
    reference = channel.fromPath(params.reference)
    refprepare(reference)
    align_varcall(
    reference,
    refprepare.out.bowtie2index,
    refprepare.out.faidx,
    reads
)

}