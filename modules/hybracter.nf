process hybracter {

    tag { sample_id + ' / ' + assembly_mode }

    publishDir "${params.outdir}/${sample_id}", pattern: "${sample_id}_hybracter_${assembly_mode}.{fa,gfa,log}", mode: 'copy'

    input:
    tuple val(sample_id), path(reads), val(assembly_mode)

    output:
    tuple val(sample_id), path("${sample_id}_hybracter_${assembly_mode}.fa"),  val("hybracter"), val(assembly_mode), emit: assembly
    tuple val(sample_id), path("${sample_id}_hybracter_${assembly_mode}.gfa"), val("hybracter"), val(assembly_mode), emit: assembly_graph
    tuple val(sample_id), path("${sample_id}_hybracter_${assembly_mode}.log"), val("hybracter"), val(assembly_mode), emit: log
    tuple val(sample_id), path("${sample_id}_hybracter_${assembly_mode}_provenance.yml"),                            emit: provenance

    script:
    short_reads       = assembly_mode == "short" || assembly_mode == "hybrid_plasmid" ? "-1 ${reads[0]} -2 ${reads[1]}" : ""
    hybrid_long_reads = assembly_mode == "hybrid_plasmid" ? "-l ${reads[2]}" : ""
    long_reads        = assembly_mode == "long"   ? "-l ${reads[0]}" : ""
    """
    printf -- "- process_name: hybracter\\n"                                                 >> ${sample_id}_hybracter_${assembly_mode}_provenance.yml
    printf -- "  tools:\\n"                                                                  >> ${sample_id}_hybracter_${assembly_mode}_provenance.yml
    printf -- "    - tool_name: hybracter\\n"                                                >> ${sample_id}_hybracter_${assembly_mode}_provenance.yml
    printf -- "      tool_version: \$(hybracter version | cut -d ' ' -f 2 | tr -d 'v')\\n"   >> ${sample_id}_hybracter_${assembly_mode}_provenance.yml

    hybracter --threads ${task.cpus} \
        ${short_reads} \
        ${hybrid_long_reads} \
	    ${long_reads} \
        -o ${sample_id}_assembly

    check_for_empty_assembly.py --assembly ${sample_id}_assembly/assembly.fasta
    sed 's/^>/>${sample_id}_/' ${sample_id}_assembly/assembly.fasta > ${sample_id}_hybracter_${assembly_mode}.fa
    cp ${sample_id}_assembly/assembly.gfa ${sample_id}_hybracter_${assembly_mode}.gfa
    cp ${sample_id}_assembly/hybracter.log ${sample_id}_hybracter_${assembly_mode}.log
    """
}
