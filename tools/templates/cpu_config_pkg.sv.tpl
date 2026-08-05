// Generated. Do not edit.
package cpu_config_pkg;
    parameter int unsigned XLEN = @xlen@;
    parameter int unsigned BITS_PER_BYTE = 8;
    parameter int unsigned HALF_BITS = 16;
    parameter int unsigned WORD_BITS = 32;

    parameter int unsigned INSTRUCTION_WORDS = @instruction_words@;
    parameter int unsigned DATA_WIDTH = @data_width@;
    parameter int unsigned DATA_BYTES = DATA_WIDTH / BITS_PER_BYTE;
    parameter int unsigned DATA_BYTE_OFFSET_BITS = $clog2(DATA_BYTES);
    parameter int unsigned DATA_MEMORY_WORDS = @data_memory_words@;
    parameter int unsigned DATA_MEMORY_LATENCY = @data_memory_latency@;

    parameter int unsigned REGISTER_ADDR_SIZE = @register_addr_size@;
    parameter int unsigned REGISTER_COUNT = @register_count@;
    parameter bit HAS_MACHINE_SOFTWARE_INTERRUPT = @has_machine_software_interrupt@;
    parameter bit HAS_MACHINE_TIMER_INTERRUPT = @has_machine_timer_interrupt@;
    parameter bit HAS_MACHINE_EXTERNAL_INTERRUPT = @has_machine_external_interrupt@;
    parameter logic [XLEN-1:0] HART_ID = @xlen@'d@hart_id@;
    parameter logic [XLEN-1:0] MISA_VALUE = @xlen@'h@misa_value@;
    parameter logic [XLEN-1:0] RESET_VECTOR = @xlen@'h@reset_vector@;
@control_enums@

    typedef struct packed {
@control_fields@
        logic register_write;
        logic load_unsigned;
    } control_t;
endpackage
