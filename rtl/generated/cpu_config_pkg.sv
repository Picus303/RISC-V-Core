// Generated. Do not edit.
package cpu_config_pkg;
    parameter int unsigned XLEN = 32;
    parameter int unsigned BITS_PER_BYTE = 8;
    parameter int unsigned HALF_BITS = 16;
    parameter int unsigned WORD_BITS = 32;

    parameter int unsigned INSTRUCTION_WORDS = 256;
    parameter int unsigned DATA_WIDTH = 32;
    parameter int unsigned DATA_BYTES = DATA_WIDTH / BITS_PER_BYTE;
    parameter int unsigned DATA_BYTE_OFFSET_BITS = $clog2(DATA_BYTES);
    parameter int unsigned DATA_MEMORY_WORDS = 256;
    parameter int unsigned DATA_MEMORY_LATENCY = 1;

    parameter int unsigned REGISTER_ADDR_SIZE = 5;
    parameter int unsigned REGISTER_COUNT = 32;
    parameter bit HAS_MACHINE_SOFTWARE_INTERRUPT = 1'b1;
    parameter bit HAS_MACHINE_TIMER_INTERRUPT = 1'b1;
    parameter bit HAS_MACHINE_EXTERNAL_INTERRUPT = 1'b1;
    parameter logic [XLEN-1:0] HART_ID = 32'd0;
    parameter logic [XLEN-1:0] MISA_VALUE = 32'h40001106;
    parameter logic [XLEN-1:0] RESET_VECTOR = 32'h00000000;
    typedef enum logic [3:0] {
        ALU_ADD = 4'd0,
        ALU_SUB = 4'd1,
        ALU_AND = 4'd2,
        ALU_OR = 4'd3,
        ALU_XOR = 4'd4,
        ALU_SLL = 4'd5,
        ALU_SRL = 4'd6,
        ALU_SRA = 4'd7,
        ALU_SLT = 4'd8,
        ALU_SLTU = 4'd9
    } alu_operation_t;

    typedef enum logic [1:0] {
        OPERAND_A_RS1 = 2'd0,
        OPERAND_A_PC = 2'd1,
        OPERAND_A_ZERO = 2'd2
    } operand_a_select_t;

    typedef enum logic {
        OPERAND_B_RS2 = 1'd0,
        OPERAND_B_IMMEDIATE = 1'd1
    } operand_b_select_t;

    typedef enum logic [2:0] {
        WRITEBACK_ALU = 3'd0,
        WRITEBACK_MEMORY = 3'd1,
        WRITEBACK_LINK = 3'd2,
        WRITEBACK_CSR = 3'd3,
        WRITEBACK_MULDIV = 3'd4,
        WRITEBACK_BITMANIP = 3'd5
    } writeback_select_t;

    typedef enum logic [4:0] {
        BITMANIP_NONE = 5'd0,
        BITMANIP_SH1ADD = 5'd1,
        BITMANIP_SH2ADD = 5'd2,
        BITMANIP_SH3ADD = 5'd3,
        BITMANIP_ANDN = 5'd4,
        BITMANIP_ORN = 5'd5,
        BITMANIP_XNOR = 5'd6,
        BITMANIP_CLZ = 5'd7,
        BITMANIP_CTZ = 5'd8,
        BITMANIP_CPOP = 5'd9,
        BITMANIP_MAX = 5'd10,
        BITMANIP_MAXU = 5'd11,
        BITMANIP_MIN = 5'd12,
        BITMANIP_MINU = 5'd13,
        BITMANIP_SEXT_B = 5'd14,
        BITMANIP_SEXT_H = 5'd15,
        BITMANIP_ZEXT_H = 5'd16,
        BITMANIP_ROL = 5'd17,
        BITMANIP_ROR = 5'd18,
        BITMANIP_ORC_B = 5'd19,
        BITMANIP_REV8 = 5'd20,
        BITMANIP_BCLR = 5'd21,
        BITMANIP_BEXT = 5'd22,
        BITMANIP_BINV = 5'd23,
        BITMANIP_BSET = 5'd24
    } bitmanip_operation_t;

    typedef enum logic [3:0] {
        MULDIV_NONE = 4'd0,
        MULDIV_MUL = 4'd1,
        MULDIV_MULH = 4'd2,
        MULDIV_MULHSU = 4'd3,
        MULDIV_MULHU = 4'd4,
        MULDIV_DIV = 4'd5,
        MULDIV_DIVU = 4'd6,
        MULDIV_REM = 4'd7,
        MULDIV_REMU = 4'd8
    } muldiv_operation_t;

    typedef enum logic [3:0] {
        BRANCH_NONE = 4'd0,
        BRANCH_EQ = 4'd1,
        BRANCH_NE = 4'd2,
        BRANCH_LT = 4'd3,
        BRANCH_GE = 4'd4,
        BRANCH_LTU = 4'd5,
        BRANCH_GEU = 4'd6,
        BRANCH_ALWAYS = 4'd7,
        BRANCH_JALR = 4'd8
    } branch_operation_t;

    typedef enum logic [1:0] {
        MEMORY_NONE = 2'd0,
        MEMORY_LOAD = 2'd1,
        MEMORY_STORE = 2'd2
    } memory_operation_t;

    typedef enum logic [1:0] {
        MEMORY_SIZE_BYTE = 2'd0,
        MEMORY_SIZE_HALF = 2'd1,
        MEMORY_SIZE_WORD = 2'd2
    } memory_size_t;

    typedef enum logic [2:0] {
        SYSTEM_NONE = 3'd0,
        SYSTEM_FENCE = 3'd1,
        SYSTEM_FENCE_I = 3'd2,
        SYSTEM_ECALL = 3'd3,
        SYSTEM_EBREAK = 3'd4,
        SYSTEM_MRET = 3'd5
    } system_operation_t;

    typedef enum logic [1:0] {
        CSR_NONE = 2'd0,
        CSR_WRITE = 2'd1,
        CSR_SET = 2'd2,
        CSR_CLEAR = 2'd3
    } csr_operation_t;

    typedef enum logic {
        CSR_SOURCE_RS1 = 1'd0,
        CSR_SOURCE_IMMEDIATE = 1'd1
    } csr_source_t;

    typedef struct packed {
        alu_operation_t alu_operation;
        operand_a_select_t operand_a;
        operand_b_select_t operand_b;
        writeback_select_t writeback;
        bitmanip_operation_t bitmanip_operation;
        muldiv_operation_t muldiv_operation;
        branch_operation_t branch;
        memory_operation_t memory_operation;
        memory_size_t memory_size;
        system_operation_t system_operation;
        csr_operation_t csr_operation;
        csr_source_t csr_source;
        logic register_write;
        logic load_unsigned;
    } control_t;
endpackage
