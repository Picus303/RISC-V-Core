module next_pc_unit (
    input  logic [cpu_config_pkg::XLEN-1:0] alu_target,
    input  cpu_config_pkg::branch_operation_t operation,
    input  logic branch_taken,
    output logic redirect,
    output logic [cpu_config_pkg::XLEN-1:0] target_address,
    output logic target_misaligned
);

    localparam logic [cpu_config_pkg::XLEN-1:0] ALIGNMENT_MASK =
        isa_pkg::IALIGN_BYTES - 1;

    always_comb begin
        redirect =
            branch_taken
            && (operation != cpu_config_pkg::BRANCH_NONE);

        // JALR efface toujours le bit 0 de la somme rs1 + immédiat.
        target_address = alu_target;
        if (operation == cpu_config_pkg::BRANCH_JALR)
            target_address[0] = 1'b0;

        // Une cible doit respecter IALIGN. Les bits contrôlés ici se
        // réduisent d'eux-mêmes quand une extension raccourcit l'alignement.
        target_misaligned = redirect && ((target_address & ALIGNMENT_MASK) != '0);
    end

endmodule
