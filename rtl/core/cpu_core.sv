module cpu_core (
    input  logic clk,
    input  logic reset,
    input  logic enable,
    input  logic stall,

    // Fenêtre de fetch : le mot aligné qui contient le PC, et le suivant.
    // Une instruction pleine largeur peut chevaucher les deux dès qu'IALIGN
    // autorise un PC aligné sur une simple parcelle.
    input  logic [isa_pkg::INSTRUCTION_BITS-1:0]            instruction_word,
    input  logic                                            instruction_word_error,
    input  logic [isa_pkg::INSTRUCTION_BITS-1:0]            next_instruction_word,
    input  logic                                            next_instruction_word_error,
    output logic [cpu_config_pkg::XLEN-1:0]                 instruction_address,

    // Source d'interruption privilégiée fournie par la plate-forme.
    input  logic                                            machine_software_interrupt,
    input  logic                                            machine_timer_interrupt,
    input  logic                                            machine_external_interrupt,

    // Interface simple vers la mémoire de données. Une requête reste valide
    // tant que data_ready vaut zéro.
    output logic                                            data_request,
    output logic                                            data_write_enable,
    output logic [cpu_config_pkg::XLEN-1:0]                 data_address,
    output logic [cpu_config_pkg::DATA_WIDTH-1:0]           data_write_data,
    output logic [cpu_config_pkg::DATA_BYTES-1:0]           data_byte_enable,
    input  logic [cpu_config_pkg::DATA_WIDTH-1:0]           data_read_data,
    input  logic                                            data_ready,
    input  logic                                            data_error,

    // Sorties utiles pour observer le cœur
    output logic [isa_pkg::INSTRUCTION_BITS-1:0]            instruction,
    // Faute d'accès telle que le cœur la voit, une fois la fenêtre réassemblée.
    output logic                                            instruction_error,
    output logic                                            illegal_instruction,
    output logic                                            instruction_address_misaligned,
    output logic                                            data_address_misaligned,
    output logic                                            stalled,

    // I/O de debug
    input  logic [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0]   debug_register_address,
    output logic [cpu_config_pkg::XLEN-1:0]                 debug_register_data
);

    logic [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0] rs1_address;
    logic [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0] rs2_address;
    logic [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0] rd_address;
    logic [csr_pkg::CSR_ADDRESS_BITS-1:0] csr_address;

    logic [cpu_config_pkg::XLEN-1:0] rs1_data;
    logic [cpu_config_pkg::XLEN-1:0] rs2_data;
    logic [cpu_config_pkg::XLEN-1:0] immediate;

    logic [cpu_config_pkg::XLEN-1:0] alu_operand_a;
    logic [cpu_config_pkg::XLEN-1:0] alu_operand_b;
    logic [cpu_config_pkg::XLEN-1:0] alu_result;
    logic [cpu_config_pkg::XLEN-1:0] writeback_data;
    logic [cpu_config_pkg::XLEN-1:0] link_address;
    logic [isa_pkg::INSTRUCTION_BITS-1:0] faulting_instruction;

    localparam logic [isa_pkg::INSTRUCTION_BITS-1:0] COMPRESSED_PARCEL_MASK =
        {isa_pkg::INSTRUCTION_BITS{1'b1}}
        >> (isa_pkg::INSTRUCTION_BITS - isa_pkg::IALIGN_BITS);
    logic [isa_pkg::INSTRUCTION_LENGTH_BITS-1:0] instruction_length;
    logic [cpu_config_pkg::XLEN-1:0] load_data;
    logic [cpu_config_pkg::XLEN-1:0] muldiv_result;
    logic [cpu_config_pkg::XLEN-1:0] bitmanip_result;
    logic [cpu_config_pkg::XLEN-1:0] csr_read_data;
    logic [cpu_config_pkg::XLEN-1:0] csr_operand;
    logic [cpu_config_pkg::XLEN-1:0] csr_write_data;

    cpu_config_pkg::control_t control;

    logic effective_register_write;
    logic new_data_request;
    logic memory_in_flight;
    logic memory_wait;
    logic muldiv_start;
    logic muldiv_busy;
    logic core_enable;
    logic branch_taken;
    logic redirect_pc;
    logic [cpu_config_pkg::XLEN-1:0] control_target_address;
    logic target_misaligned;
    logic data_alignment_fault;
    logic decoded_illegal_instruction;
    logic csr_access;
    logic csr_address_valid;
    logic csr_write_allowed;
    logic csr_write_requested;
    logic csr_access_illegal;
    logic effective_csr_write;
    logic trap_taken;
    logic [cpu_config_pkg::XLEN-1:0] trap_cause;
    logic [cpu_config_pkg::XLEN-1:0] trap_value;
    logic [cpu_config_pkg::XLEN-1:0] trap_vector;
    logic fetch_redirect;
    logic [cpu_config_pkg::XLEN-1:0] fetch_target_address;
    logic return_from_trap;
    logic [cpu_config_pkg::XLEN-1:0] return_address;
    logic machine_interrupt_enable;
    logic [cpu_config_pkg::XLEN-1:0] machine_interrupt_enable_bits;
    logic [cpu_config_pkg::XLEN-1:0] machine_interrupt_pending_bits;
    logic machine_software_interrupt_request;
    logic machine_timer_interrupt_request;
    logic machine_external_interrupt_request;
    logic any_machine_interrupt_request;

    assign machine_software_interrupt_request =
        machine_interrupt_enable
        && machine_interrupt_enable_bits[csr_pkg::MIE_MSIE_BIT]
        && machine_interrupt_pending_bits[csr_pkg::MIP_MSIP_BIT]
        && !memory_in_flight;
    assign machine_timer_interrupt_request =
        machine_interrupt_enable
        && machine_interrupt_enable_bits[csr_pkg::MIE_MTIE_BIT]
        && machine_interrupt_pending_bits[csr_pkg::MIP_MTIP_BIT]
        && !memory_in_flight;
    assign machine_external_interrupt_request =
        machine_interrupt_enable
        && machine_interrupt_enable_bits[csr_pkg::MIE_MEIE_BIT]
        && machine_interrupt_pending_bits[csr_pkg::MIP_MEIP_BIT]
        && !memory_in_flight;
    assign any_machine_interrupt_request =
        machine_software_interrupt_request
        || machine_timer_interrupt_request
        || machine_external_interrupt_request;

    assign csr_access = control.csr_operation != cpu_config_pkg::CSR_NONE;
    assign csr_access_illegal =
        csr_access
        && (!csr_address_valid || (csr_write_requested && !csr_write_allowed));
    assign illegal_instruction =
        !instruction_error
        && (decoded_illegal_instruction || csr_access_illegal);
    assign return_from_trap =
        core_enable
        && !reset
        && !instruction_error
        && (control.system_operation == cpu_config_pkg::SYSTEM_MRET);
    assign fetch_redirect = trap_taken || return_from_trap || redirect_pc;
    assign fetch_target_address =
        trap_taken
        ? trap_vector
        : (return_from_trap ? return_address : control_target_address);

    /*
     * mtval reçoit l'encodage réellement fautif. Une instruction compressée
     * n'occupe que sa parcelle : la suivante, présente dans la fenêtre de
     * fetch, ne lui appartient pas.
     */
    assign faulting_instruction =
        (instruction_length == isa_pkg::FULL_INSTRUCTION_LENGTH)
        ? instruction
        : (instruction & COMPRESSED_PARCEL_MASK);

    assign memory_wait = data_request && !data_ready;
    assign instruction_address_misaligned =
        enable
        && !reset
        && !stall
        && !instruction_error
        && !illegal_instruction
        && target_misaligned;
    assign data_address_misaligned =
        enable
        && !reset
        && !stall
        && !instruction_error
        && !illegal_instruction
        && data_alignment_fault;
    assign stalled =
        stall
        || memory_wait
        || muldiv_busy;
    assign core_enable = enable && !stalled;
    // L'adresse de retour de JAL et JALR suit l'instruction, dont la
    // longueur n'est pas forcément celle d'un mot.
    assign link_address =
        instruction_address
        + {{(cpu_config_pkg::XLEN - isa_pkg::INSTRUCTION_LENGTH_BITS){1'b0}},
           instruction_length};

    /*
     * Pendant le reset, ou si le cœur est arrêté, aucune instruction
     * ne doit écrire dans le banc de registres.
     */
    assign effective_register_write =
        core_enable
        && !reset
        && control.register_write
        && !illegal_instruction
        && !trap_taken
        && !(data_request && data_error);

    assign effective_csr_write =
        core_enable
        && !reset
        && !decoded_illegal_instruction
        && !csr_access_illegal
        && !trap_taken
        && csr_write_requested;

    /*
     * DATA MEMORY REQUEST
     *
     * Loads et stores gardent la requête, l'adresse et les contrôles stables
     * jusqu'à data_ready.
     */
    assign new_data_request =
        enable
        && !reset
        && !stall
        && !any_machine_interrupt_request
        && !instruction_error
        && !illegal_instruction
        && !data_alignment_fault
        && (control.memory_operation != cpu_config_pkg::MEMORY_NONE);
    assign data_request = !reset && (memory_in_flight || new_data_request);

    /*
     * MULTIPLICATION ET DIVISION
     *
     * Même condition de départ qu'une requête mémoire : une instruction dont
     * le résultat sera de toute façon jeté n'a pas à mobiliser l'unité.
     */
    assign muldiv_start =
        enable
        && !reset
        && !stall
        && !any_machine_interrupt_request
        && !instruction_error
        && !illegal_instruction
        && (control.muldiv_operation != cpu_config_pkg::MULDIV_NONE);
    assign data_write_enable =
        data_request
        && (control.memory_operation == cpu_config_pkg::MEMORY_STORE);
    assign data_address = alu_result;

    /*
     * Une requête acceptée doit rester présentée jusqu'à ready, même si une
     * interruption arrive entre-temps. L'interruption sera arbitrée juste
     * après la fin de la transaction, à la frontière d'instruction suivante.
     */
    always_ff @(posedge clk) begin
        if (reset) begin
            memory_in_flight <= 1'b0;
        end else if (memory_in_flight) begin
            if (data_ready)
                memory_in_flight <= 1'b0;
        end else if (new_data_request && !data_ready) begin
            memory_in_flight <= 1'b1;
        end
    end

    /*
     * FETCH
     *
     * Le PC avance de 4 par défaut. Une branche prise, JAL ou JALR charge la
     * cible calculée en parallèle par l'ALU.
     */
    fetch_unit fetch (
        .clk                 (clk),
        .reset               (reset),
        .enable              (core_enable),
        .load_target         (fetch_redirect),
        .target_address      (fetch_target_address),
        .instruction_word    (instruction_word),
        .instruction_word_error (instruction_word_error),
        .next_instruction_word  (next_instruction_word),
        .next_instruction_word_error (next_instruction_word_error),
        .instruction_address (instruction_address),
        .instruction         (instruction),
        .instruction_length  (instruction_length),
        .instruction_error   (instruction_error)
    );

    /*
     * DECODE
     */
    instruction_decoder decoder (
        .fetched_instruction (instruction),

        .opcode              (),
        .rd                  (rd_address),
        .funct3              (),
        .rs1                 (rs1_address),
        .rs2                 (rs2_address),
        .funct7              (),
        .csr                 (csr_address),

        .immediate           (immediate),
        .instruction_id      (),
        .control             (control),
        .illegal_instruction (decoded_illegal_instruction)
    );

    /*
     * REGISTER READ / WRITEBACK
     */
    register_file register_file_instance (
        .clk          (clk),
        .write_enable (effective_register_write),

        .rs1_address  (rs1_address),
        .rs2_address  (rs2_address),

        .rd_address   (rd_address),
        .rd_data      (writeback_data),

        .rs1_data     (rs1_data),
        .rs2_data     (rs2_data),

        .debug_address (debug_register_address),
        .debug_data    (debug_register_data)
    );

    /*
     * EXECUTE
     *
     * Les sélections sont générales : l'ALU calcule aussi les cibles PC+imm
     * et rs1+imm pendant que branch_unit compare directement rs1 et rs2.
     */
    always_comb begin
        case (control.operand_a)
            cpu_config_pkg::OPERAND_A_PC:   alu_operand_a = instruction_address;
            cpu_config_pkg::OPERAND_A_ZERO: alu_operand_a = '0;
            default:                        alu_operand_a = rs1_data;
        endcase

        case (control.operand_b)
            cpu_config_pkg::OPERAND_B_IMMEDIATE: alu_operand_b = immediate;
            default:                             alu_operand_b = rs2_data;
        endcase

        case (control.writeback)
            cpu_config_pkg::WRITEBACK_MEMORY:    writeback_data = load_data;
            cpu_config_pkg::WRITEBACK_LINK:      writeback_data = link_address;
            cpu_config_pkg::WRITEBACK_CSR:       writeback_data = csr_read_data;
            cpu_config_pkg::WRITEBACK_MULDIV:    writeback_data = muldiv_result;
            cpu_config_pkg::WRITEBACK_BITMANIP:  writeback_data = bitmanip_result;
            default:                             writeback_data = alu_result;
        endcase

        csr_operand = rs1_data;
        if (control.csr_source == cpu_config_pkg::CSR_SOURCE_IMMEDIATE) begin
            csr_operand = '0;
            csr_operand[4:0] = rs1_address;
        end
    end

    alu alu_instance (
        .a         (alu_operand_a),
        .b         (alu_operand_b),
        .operation (control.alu_operation),
        .result    (alu_result)
    );

    bitmanip_unit bitmanip (
        .a         (alu_operand_a),
        .b         (alu_operand_b),
        .operation (control.bitmanip_operation),
        .result    (bitmanip_result)
    );

    mul_div_unit mul_div (
        .clk       (clk),
        .reset     (reset),
        .operand_a (rs1_data),
        .operand_b (rs2_data),
        .operation (control.muldiv_operation),
        .start     (muldiv_start),
        .retire    (core_enable),
        .busy      (muldiv_busy),
        .result    (muldiv_result)
    );

    branch_unit branches (
        .a         (rs1_data),
        .b         (rs2_data),
        .operation (control.branch),
        .taken     (branch_taken)
    );

    next_pc_unit next_pc (
        .alu_target        (alu_result),
        .operation         (control.branch),
        .branch_taken      (branch_taken),
        .redirect          (redirect_pc),
        .target_address    (control_target_address),
        .target_misaligned (target_misaligned)
    );

    load_store_unit load_store (
        .effective_address  (alu_result),
        .store_data         (rs2_data),
        .memory_read_data   (data_read_data),
        .memory_operation   (control.memory_operation),
        .memory_size        (control.memory_size),
        .load_unsigned      (control.load_unsigned),
        .load_data          (load_data),
        .memory_write_data  (data_write_data),
        .memory_byte_enable (data_byte_enable),
        .address_misaligned (data_alignment_fault)
    );

    /*
     * CSR
     *
     * csr_unit calcule la transformation demandee par Zicsr. csr_file reste
     * responsable du stockage et des contraintes propres a chaque registre.
     */
    csr_unit csr_execute (
        .old_value       (csr_read_data),
        .operand         (csr_operand),
        // Le meme champ [19:15] code rs1 ou l'immediat zimm de cinq bits.
        .source_is_zero  (rs1_address == '0),
        .operation       (control.csr_operation),
        .new_value       (csr_write_data),
        .write_requested (csr_write_requested)
    );

    csr_file csr_registers (
        .clk             (clk),
        .reset           (reset),
        .address         (csr_address),
        .write_enable    (effective_csr_write),
        .write_data      (csr_write_data),
        .trap_enter      (trap_taken),
        .trap_pc         (instruction_address),
        .trap_cause      (trap_cause),
        .trap_value      (trap_value),
        .trap_return     (return_from_trap),
        .machine_software_interrupt_pending(machine_software_interrupt),
        .machine_timer_interrupt_pending(machine_timer_interrupt),
        .machine_external_interrupt_pending(machine_external_interrupt),
        .read_data       (csr_read_data),
        .address_valid   (csr_address_valid),
        .write_allowed   (csr_write_allowed),
        .trap_vector     (trap_vector),
        .return_address  (return_address),
        .machine_interrupt_enable(machine_interrupt_enable),
        .machine_interrupt_enable_bits(machine_interrupt_enable_bits),
        .machine_interrupt_pending_bits(machine_interrupt_pending_bits)
    );

    trap_controller traps (
        .instruction_valid   (core_enable && !reset),
        .illegal_instruction (illegal_instruction),
        .environment_call    (
            control.system_operation == cpu_config_pkg::SYSTEM_ECALL
        ),
        .breakpoint          (
            control.system_operation == cpu_config_pkg::SYSTEM_EBREAK
        ),
        .instruction_access_fault(instruction_error),
        .instruction_address_misaligned(instruction_address_misaligned),
        .load_access_fault   (
            data_request
            && data_ready
            && data_error
            && (control.memory_operation == cpu_config_pkg::MEMORY_LOAD)
        ),
        .load_address_misaligned(
            data_address_misaligned
            && (control.memory_operation == cpu_config_pkg::MEMORY_LOAD)
        ),
        .store_access_fault  (
            data_request
            && data_ready
            && data_error
            && (control.memory_operation == cpu_config_pkg::MEMORY_STORE)
        ),
        .store_address_misaligned(
            data_address_misaligned
            && (control.memory_operation == cpu_config_pkg::MEMORY_STORE)
        ),
        .instruction         (faulting_instruction),
        .fault_address       (
            instruction_error
            ? instruction_address
            : (instruction_address_misaligned ? control_target_address : data_address)
        ),
        .machine_software_interrupt_request(machine_software_interrupt_request),
        .machine_timer_interrupt_request(machine_timer_interrupt_request),
        .machine_external_interrupt_request(machine_external_interrupt_request),
        .trap_taken          (trap_taken),
        .trap_cause          (trap_cause),
        .trap_value          (trap_value)
    );

endmodule
