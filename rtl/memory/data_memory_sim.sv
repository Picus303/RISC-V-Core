// Modèle comportemental de RAM de données destiné à la simulation.
// Il expose une interface request/ready : une seule transaction peut être en
// vol et la réponse reste valide pendant un cycle complet.
module data_memory_sim #(
    parameter int unsigned DATA_WIDTH = cpu_config_pkg::DATA_WIDTH,
    parameter int unsigned WORD_COUNT = cpu_config_pkg::DATA_MEMORY_WORDS,
    parameter int unsigned RESPONSE_LATENCY = cpu_config_pkg::DATA_MEMORY_LATENCY
) (
    input  logic                                  clk,
    input  logic                                  reset,
    input  logic                                  request,
    input  logic                                  write_enable,
    input  logic [cpu_config_pkg::XLEN-1:0]       address,
    input  logic [DATA_WIDTH-1:0]                 write_data,
    input  logic [(DATA_WIDTH/cpu_config_pkg::BITS_PER_BYTE)-1:0] byte_enable,

    output logic [DATA_WIDTH-1:0]                 read_data,
    output logic                                  ready,
    output logic                                  error
);

    localparam int unsigned DATA_BYTES =
        DATA_WIDTH / cpu_config_pkg::BITS_PER_BYTE;
    localparam int unsigned ADDRESS_SHIFT = $clog2(DATA_BYTES);
    localparam int unsigned INDEX_BITS =
        (WORD_COUNT <= 1) ? 1 : $clog2(WORD_COUNT);
    localparam int unsigned COUNTER_BITS =
        (RESPONSE_LATENCY <= 1) ? 1 : $clog2(RESPONSE_LATENCY + 1);
    localparam logic [cpu_config_pkg::XLEN-1:0] MEMORY_BYTES =
        WORD_COUNT * DATA_BYTES;

    typedef enum logic [1:0] {
        IDLE,
        WAIT_RESPONSE,
        RESPONSE
    } state_t;

    state_t state;
    logic [COUNTER_BITS-1:0] cycles_remaining;
    logic pending_write_enable;
    logic pending_address_valid;
    logic [INDEX_BITS-1:0] pending_word_index;
    logic [DATA_WIDTH-1:0] pending_write_data;
    logic [DATA_BYTES-1:0] pending_byte_enable;

    logic [DATA_WIDTH-1:0] memory_words [0:WORD_COUNT-1];
    string data_file;
    integer word;

    initial begin
        if (DATA_WIDTH < cpu_config_pkg::WORD_BITS)
            $fatal(1, "DATA_WIDTH must be at least one RISC-V word");
        if ((DATA_WIDTH % cpu_config_pkg::BITS_PER_BYTE) != 0)
            $fatal(1, "DATA_WIDTH must contain a whole number of bytes");
        if ((DATA_BYTES & (DATA_BYTES - 1)) != 0)
            $fatal(1, "DATA_BYTES must be a power of two");
        if (WORD_COUNT == 0)
            $fatal(1, "WORD_COUNT must be greater than zero");
        if (RESPONSE_LATENCY == 0)
            $fatal(1, "RESPONSE_LATENCY must be at least one cycle");

        for (word = 0; word < WORD_COUNT; word = word + 1)
            memory_words[word] = '0;

        if ($value$plusargs("DATA=%s", data_file)) begin
            $display("Loading data memory from %s", data_file);
            $readmemh(data_file, memory_words);
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            cycles_remaining <= '0;
            pending_write_enable <= 1'b0;
            pending_address_valid <= 1'b0;
            pending_word_index <= '0;
            pending_write_data <= '0;
            pending_byte_enable <= '0;
            read_data <= '0;
            ready <= 1'b0;
            error <= 1'b0;
        end
        else begin
            case (state)
                IDLE: begin
                    ready <= 1'b0;
                    error <= 1'b0;

                    if (request) begin
                        pending_write_enable <= write_enable;
                        pending_address_valid <= address < MEMORY_BYTES;
                        pending_word_index <=
                            address[INDEX_BITS+ADDRESS_SHIFT-1:ADDRESS_SHIFT];
                        pending_write_data <= write_data;
                        pending_byte_enable <= byte_enable;
                        cycles_remaining <= COUNTER_BITS'(RESPONSE_LATENCY);
                        state <= WAIT_RESPONSE;
                    end
                end

                WAIT_RESPONSE: begin
                    if (cycles_remaining > 1) begin
                        cycles_remaining <= cycles_remaining - 1'b1;
                    end
                    else begin
                        if (pending_address_valid) begin
                            read_data <= memory_words[pending_word_index];
                            error <= 1'b0;

                            if (pending_write_enable) begin
                                for (int unsigned lane = 0; lane < DATA_BYTES; lane++) begin
                                    if (pending_byte_enable[lane])
                                        memory_words[pending_word_index]
                                            [lane*cpu_config_pkg::BITS_PER_BYTE
                                             +: cpu_config_pkg::BITS_PER_BYTE]
                                            <= pending_write_data
                                               [lane*cpu_config_pkg::BITS_PER_BYTE
                                                +: cpu_config_pkg::BITS_PER_BYTE];
                                end
                            end
                        end
                        else begin
                            read_data <= '0;
                            error <= 1'b1;
                        end

                        ready <= 1'b1;
                        state <= RESPONSE;
                    end
                end

                default: begin // RESPONSE
                    ready <= 1'b0;
                    error <= 1'b0;
                    state <= IDLE;
                end
            endcase
        end
    end

endmodule
