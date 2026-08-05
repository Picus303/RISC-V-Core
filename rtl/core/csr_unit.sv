module csr_unit (
    input  logic [cpu_config_pkg::XLEN-1:0] old_value,
    input  logic [cpu_config_pkg::XLEN-1:0] operand,
    input  logic                             source_is_zero,
    input  cpu_config_pkg::csr_operation_t  operation,

    output logic [cpu_config_pkg::XLEN-1:0] new_value,
    output logic                             write_requested
);
    /*
     * Les six instructions Zicsr se ramenent a ces trois operations. Pour
     * SET et CLEAR, c'est le champ source nul (rs1=x0 ou zimm=0), et non la
     * valeur de l'operande, qui supprime l'ecriture. Un registre x1 contenant
     * zero demande donc bien une ecriture, contrairement a x0.
     */
    always_comb begin
        new_value = old_value;
        write_requested = 1'b0;

        case (operation)
            cpu_config_pkg::CSR_WRITE: begin
                new_value = operand;
                write_requested = 1'b1;
            end
            cpu_config_pkg::CSR_SET: begin
                new_value = old_value | operand;
                write_requested = !source_is_zero;
            end
            cpu_config_pkg::CSR_CLEAR: begin
                new_value = old_value & ~operand;
                write_requested = !source_is_zero;
            end
            default: begin end
        endcase
    end
endmodule
