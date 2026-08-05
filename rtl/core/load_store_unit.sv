module load_store_unit (
    input  logic [cpu_config_pkg::XLEN-1:0] effective_address,
    input  logic [cpu_config_pkg::XLEN-1:0] store_data,
    input  logic [cpu_config_pkg::DATA_WIDTH-1:0] memory_read_data,
    input  cpu_config_pkg::memory_operation_t memory_operation,
    input  cpu_config_pkg::memory_size_t memory_size,
    input  logic load_unsigned,

    output logic [cpu_config_pkg::XLEN-1:0] load_data,
    output logic [cpu_config_pkg::DATA_WIDTH-1:0] memory_write_data,
    output logic [cpu_config_pkg::DATA_BYTES-1:0] memory_byte_enable,
    output logic address_misaligned
);

    localparam int unsigned BIT_OFFSET_BITS = $clog2(cpu_config_pkg::DATA_WIDTH);
    localparam int unsigned BYTE_BIT_OFFSET_BITS =
        $clog2(cpu_config_pkg::BITS_PER_BYTE);
    // Un octet occupe évidemment une lane ; la constante existe pour que les
    // trois tailles d'accès se lisent de la même façon.
    localparam int unsigned BYTE_COUNT = 1;
    localparam int unsigned HALF_BYTE_COUNT =
        cpu_config_pkg::HALF_BITS / cpu_config_pkg::BITS_PER_BYTE;
    localparam int unsigned WORD_BYTE_COUNT =
        cpu_config_pkg::WORD_BITS / cpu_config_pkg::BITS_PER_BYTE;

    logic [cpu_config_pkg::DATA_WIDTH-1:0] shifted_read_data;
    logic [cpu_config_pkg::DATA_BYTE_OFFSET_BITS-1:0] lane_index;
    logic [BIT_OFFSET_BITS-1:0] bit_offset;

    function automatic logic [cpu_config_pkg::DATA_BYTES-1:0] lane_mask(
        input int unsigned byte_count
    );
        lane_mask = '0;
        for (int unsigned lane = 0; lane < cpu_config_pkg::DATA_BYTES; lane++) begin
            if (lane < byte_count)
                lane_mask[lane] = 1'b1;
        end
    endfunction

    // L'adresse exposée par le cœur est une adresse d'octet. Les bits faibles
    // nécessaires sélectionnent une lane dans le mot renvoyé par la RAM.
    // Ajouter log2(8) zéros convertit ce numéro d'octet en décalage de bits.
    assign lane_index =
        effective_address[cpu_config_pkg::DATA_BYTE_OFFSET_BITS-1:0];
    assign bit_offset = {lane_index, {BYTE_BIT_OFFSET_BITS{1'b0}}};
    assign shifted_read_data = memory_read_data >> bit_offset;

    always_comb begin
        load_data = '0;
        memory_write_data = '0;
        memory_byte_enable = '0;
        address_misaligned = 1'b0;

        if (memory_operation != cpu_config_pkg::MEMORY_NONE) begin
            case (memory_size)
                cpu_config_pkg::MEMORY_SIZE_BYTE: begin
                    if (load_unsigned)
                        load_data =
                            {{(cpu_config_pkg::XLEN-cpu_config_pkg::BITS_PER_BYTE){1'b0}},
                             shifted_read_data[cpu_config_pkg::BITS_PER_BYTE-1:0]};
                    else
                        load_data =
                            {{(cpu_config_pkg::XLEN-cpu_config_pkg::BITS_PER_BYTE)
                              {shifted_read_data[cpu_config_pkg::BITS_PER_BYTE-1]}},
                             shifted_read_data[cpu_config_pkg::BITS_PER_BYTE-1:0]};

                    if (memory_operation == cpu_config_pkg::MEMORY_STORE) begin
                        memory_byte_enable = lane_mask(BYTE_COUNT) << lane_index;
                        memory_write_data =
                            {{(cpu_config_pkg::DATA_WIDTH-cpu_config_pkg::BITS_PER_BYTE){1'b0}},
                             store_data[cpu_config_pkg::BITS_PER_BYTE-1:0]}
                            << bit_offset;
                    end
                end

                cpu_config_pkg::MEMORY_SIZE_HALF: begin
                    address_misaligned = effective_address[0];

                    if (load_unsigned)
                        load_data =
                            {{(cpu_config_pkg::XLEN-cpu_config_pkg::HALF_BITS){1'b0}},
                             shifted_read_data[cpu_config_pkg::HALF_BITS-1:0]};
                    else
                        load_data =
                            {{(cpu_config_pkg::XLEN-cpu_config_pkg::HALF_BITS)
                              {shifted_read_data[cpu_config_pkg::HALF_BITS-1]}},
                             shifted_read_data[cpu_config_pkg::HALF_BITS-1:0]};

                    if (memory_operation == cpu_config_pkg::MEMORY_STORE) begin
                        memory_byte_enable = lane_mask(HALF_BYTE_COUNT) << lane_index;
                        memory_write_data =
                            {{(cpu_config_pkg::DATA_WIDTH-cpu_config_pkg::HALF_BITS){1'b0}},
                             store_data[cpu_config_pkg::HALF_BITS-1:0]}
                            << bit_offset;
                    end
                end

                cpu_config_pkg::MEMORY_SIZE_WORD: begin
                    address_misaligned = |effective_address[1:0];

                    if (load_unsigned)
                        load_data =
                            {{(cpu_config_pkg::XLEN-cpu_config_pkg::WORD_BITS){1'b0}},
                             shifted_read_data[cpu_config_pkg::WORD_BITS-1:0]};
                    else
                        load_data =
                            {{(cpu_config_pkg::XLEN-cpu_config_pkg::WORD_BITS)
                              {shifted_read_data[cpu_config_pkg::WORD_BITS-1]}},
                             shifted_read_data[cpu_config_pkg::WORD_BITS-1:0]};

                    if (memory_operation == cpu_config_pkg::MEMORY_STORE) begin
                        memory_byte_enable = lane_mask(WORD_BYTE_COUNT) << lane_index;
                        memory_write_data =
                            {{(cpu_config_pkg::DATA_WIDTH-cpu_config_pkg::WORD_BITS){1'b0}},
                             store_data[cpu_config_pkg::WORD_BITS-1:0]}
                            << bit_offset;
                    end
                end

                default: address_misaligned = 1'b1;
            endcase
        end
    end

endmodule
