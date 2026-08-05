module csr_file (
    input  logic clk,
    input  logic reset,

    input  logic [csr_pkg::CSR_ADDRESS_BITS-1:0] address,
    input  logic                                  write_enable,
    input  logic [cpu_config_pkg::XLEN-1:0]       write_data,

    // Mise a jour materielle atomique lors de l'entree en trap.
    input  logic                                  trap_enter,
    input  logic [cpu_config_pkg::XLEN-1:0]       trap_pc,
    input  logic [cpu_config_pkg::XLEN-1:0]       trap_cause,
    input  logic [cpu_config_pkg::XLEN-1:0]       trap_value,
    input  logic                                  trap_return,
    input  logic                                  machine_software_interrupt_pending,
    input  logic                                  machine_timer_interrupt_pending,
    input  logic                                  machine_external_interrupt_pending,

    output logic [cpu_config_pkg::XLEN-1:0]       read_data,
    output logic                                  address_valid,
    output logic                                  write_allowed,
    output logic [cpu_config_pkg::XLEN-1:0]       trap_vector,
    output logic [cpu_config_pkg::XLEN-1:0]       return_address,
    output logic                                  machine_interrupt_enable,
    output logic [cpu_config_pkg::XLEN-1:0]       machine_interrupt_enable_bits,
    output logic [cpu_config_pkg::XLEN-1:0]       machine_interrupt_pending_bits
);

    localparam logic [cpu_config_pkg::XLEN-1:0] INSTRUCTION_ALIGNMENT_MASK =
        isa_pkg::IALIGN_BYTES - 1;
    logic [cpu_config_pkg::XLEN-1:0] mstatus;
    logic [cpu_config_pkg::XLEN-1:0] mie;
    logic [cpu_config_pkg::XLEN-1:0] mip;
    logic [cpu_config_pkg::XLEN-1:0] mtvec;
    logic [cpu_config_pkg::XLEN-1:0] mscratch;
    logic [cpu_config_pkg::XLEN-1:0] mepc;
    logic [cpu_config_pkg::XLEN-1:0] mcause;
    logic [cpu_config_pkg::XLEN-1:0] mtval;

    assign trap_vector = mtvec;
    assign return_address = mepc;
    assign machine_interrupt_enable = mstatus[csr_pkg::MSTATUS_MIE_BIT];
    assign machine_interrupt_enable_bits = mie;
    assign machine_interrupt_pending_bits = mip;

    always_comb begin
        mip = '0;
        mip[csr_pkg::MIP_MSIP_BIT] =
            cpu_config_pkg::HAS_MACHINE_SOFTWARE_INTERRUPT
            && machine_software_interrupt_pending;
        mip[csr_pkg::MIP_MTIP_BIT] =
            cpu_config_pkg::HAS_MACHINE_TIMER_INTERRUPT
            && machine_timer_interrupt_pending;
        mip[csr_pkg::MIP_MEIP_BIT] =
            cpu_config_pkg::HAS_MACHINE_EXTERNAL_INTERRUPT
            && machine_external_interrupt_pending;
    end

    /*
     * Lecture asynchrone, comme pour le banc de registres generaux. Les CSR
     * d'identification sont valides mais en lecture seule. Une valeur nulle
     * signifie ici "identifiant non renseigne", ce que l'ISA autorise.
     */
    always_comb begin
        read_data = '0;
        address_valid = 1'b1;
        write_allowed = 1'b0;

        case (address)
            csr_pkg::CSR_MSTATUS: begin
                read_data = mstatus;
                write_allowed = 1'b1;
            end
            csr_pkg::CSR_MISA: begin
                read_data = cpu_config_pkg::MISA_VALUE;
            end
            csr_pkg::CSR_MIE: begin
                read_data = mie;
                write_allowed = 1'b1;
            end
            csr_pkg::CSR_MTVEC: begin
                read_data = mtvec;
                write_allowed = 1'b1;
            end
            csr_pkg::CSR_MSCRATCH: begin
                read_data = mscratch;
                write_allowed = 1'b1;
            end
            csr_pkg::CSR_MEPC: begin
                read_data = mepc;
                write_allowed = 1'b1;
            end
            csr_pkg::CSR_MCAUSE: begin
                read_data = mcause;
                write_allowed = 1'b1;
            end
            csr_pkg::CSR_MTVAL: begin
                read_data = mtval;
                write_allowed = 1'b1;
            end
            csr_pkg::CSR_MIP: begin
                read_data = mip;
                // Les trois bits implémentés sont pilotés par la plate-forme.
                write_allowed = 1'b1;
            end
            csr_pkg::CSR_MVENDORID,
            csr_pkg::CSR_MARCHID,
            csr_pkg::CSR_MIMPID: begin
                read_data = '0;
            end
            csr_pkg::CSR_MHARTID: begin
                read_data = cpu_config_pkg::HART_ID;
            end
            default: begin
                address_valid = 1'b0;
            end
        endcase
    end

    /*
     * Ecriture synchrone. Les masques ci-dessous sont des comportements WARL:
     * le logiciel peut proposer XLEN bits, le materiel ne conserve que les
     * valeurs qu'il sait reellement prendre en charge.
     */
    always_ff @(posedge clk) begin
        if (reset) begin
            mstatus <= '0;
            mstatus[csr_pkg::MSTATUS_MPP_MSB:csr_pkg::MSTATUS_MPP_LSB]
                <= csr_pkg::PRIVILEGE_MACHINE;
            mie      <= '0;
            mtvec    <= '0;
            mscratch <= '0;
            mepc     <= '0;
            mcause   <= '0;
            mtval    <= '0;
        end else if (trap_enter) begin
            /*
             * Une entree en trap modifie plusieurs CSR au meme front. Elle a
             * priorite sur une ecriture logicielle provenant de Zicsr.
             */
            mepc <= {trap_pc[cpu_config_pkg::XLEN-1:2], 2'b00};
            mcause <= trap_cause;
            mtval <= trap_value;
            mstatus[csr_pkg::MSTATUS_MPIE_BIT]
                <= mstatus[csr_pkg::MSTATUS_MIE_BIT];
            mstatus[csr_pkg::MSTATUS_MIE_BIT] <= 1'b0;
            mstatus[csr_pkg::MSTATUS_MPP_MSB:csr_pkg::MSTATUS_MPP_LSB]
                <= csr_pkg::PRIVILEGE_MACHINE;
        end else if (trap_return) begin
            /* MRET restaure l'etat d'interruption sauvegarde par le trap. */
            mstatus[csr_pkg::MSTATUS_MIE_BIT]
                <= mstatus[csr_pkg::MSTATUS_MPIE_BIT];
            mstatus[csr_pkg::MSTATUS_MPIE_BIT] <= 1'b1;
            mstatus[csr_pkg::MSTATUS_MPP_MSB:csr_pkg::MSTATUS_MPP_LSB]
                <= csr_pkg::PRIVILEGE_MACHINE;
        end else if (write_enable && write_allowed) begin
            case (address)
                csr_pkg::CSR_MSTATUS: begin
                    // Pour l'instant seuls MIE et MPIE sont variables.
                    mstatus <= '0;
                    mstatus[csr_pkg::MSTATUS_MIE_BIT]
                        <= write_data[csr_pkg::MSTATUS_MIE_BIT];
                    mstatus[csr_pkg::MSTATUS_MPIE_BIT]
                        <= write_data[csr_pkg::MSTATUS_MPIE_BIT];
                    mstatus[csr_pkg::MSTATUS_MPP_MSB:csr_pkg::MSTATUS_MPP_LSB]
                        <= csr_pkg::PRIVILEGE_MACHINE;
                end
                csr_pkg::CSR_MTVEC: begin
                    // Seul le mode direct (MODE=0) est pris en charge.
                    mtvec <= {write_data[cpu_config_pkg::XLEN-1:2], 2'b00};
                end
                csr_pkg::CSR_MIE: begin
                    mie <= '0;
                    if (cpu_config_pkg::HAS_MACHINE_SOFTWARE_INTERRUPT)
                        mie[csr_pkg::MIE_MSIE_BIT]
                            <= write_data[csr_pkg::MIE_MSIE_BIT];
                    if (cpu_config_pkg::HAS_MACHINE_TIMER_INTERRUPT)
                        mie[csr_pkg::MIE_MTIE_BIT]
                            <= write_data[csr_pkg::MIE_MTIE_BIT];
                    if (cpu_config_pkg::HAS_MACHINE_EXTERNAL_INTERRUPT)
                        mie[csr_pkg::MIE_MEIE_BIT]
                            <= write_data[csr_pkg::MIE_MEIE_BIT];
                end
                csr_pkg::CSR_MSCRATCH: mscratch <= write_data;
                csr_pkg::CSR_MEPC: begin
                    // mepc ne peut désigner qu'une adresse d'instruction
                    // valide : les bits interdits par IALIGN sont ignorés.
                    mepc <= write_data & ~INSTRUCTION_ALIGNMENT_MASK;
                end
                csr_pkg::CSR_MCAUSE: mcause <= write_data;
                csr_pkg::CSR_MTVAL:  mtval <= write_data;
                // MSIP, MTIP et MEIP reflètent les entrées de la plate-forme.
                csr_pkg::CSR_MIP: begin end
                default: begin end
            endcase
        end
    end
endmodule
