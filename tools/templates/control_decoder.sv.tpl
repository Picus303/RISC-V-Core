// Generated from config/microarchitecture.toml. Do not edit.
module control_decoder (
    input  isa_pkg::instruction_id_t instruction_id,
    output cpu_config_pkg::control_t control
);
    always_comb begin
@defaults@
        case (instruction_id)
@cases@
            default: begin end
        endcase
    end
endmodule
