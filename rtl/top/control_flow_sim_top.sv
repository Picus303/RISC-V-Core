module control_flow_sim_top (
    input  logic [cpu_config_pkg::XLEN-1:0] a,
    input  logic [cpu_config_pkg::XLEN-1:0] b,
    input  logic [cpu_config_pkg::XLEN-1:0] alu_target,
    input  cpu_config_pkg::branch_operation_t operation,
    output logic branch_taken,
    output logic redirect,
    output logic [cpu_config_pkg::XLEN-1:0] target_address,
    output logic target_misaligned
);

    branch_unit branch (
        .a         (a),
        .b         (b),
        .operation (operation),
        .taken     (branch_taken)
    );

    next_pc_unit next_pc (
        .alu_target       (alu_target),
        .operation        (operation),
        .branch_taken     (branch_taken),
        .redirect         (redirect),
        .target_address   (target_address),
        .target_misaligned(target_misaligned)
    );

endmodule
