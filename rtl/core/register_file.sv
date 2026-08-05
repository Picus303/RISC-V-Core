module register_file (
    input   logic                                               clk,
    input   logic                                               write_enable,
    input   logic   [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0]    rs1_address,
    input   logic   [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0]    rs2_address,
    input   logic   [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0]    rd_address,
    input   logic   [cpu_config_pkg::XLEN-1:0]                  rd_data,
    input   logic   [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0]    debug_address,

    output  logic   [cpu_config_pkg::XLEN-1:0]                  rs1_data,
    output  logic   [cpu_config_pkg::XLEN-1:0]                  rs2_data,
    output  logic   [cpu_config_pkg::XLEN-1:0]                  debug_data
);

    logic [cpu_config_pkg::XLEN-1:0] registers [0:cpu_config_pkg::REGISTER_COUNT-1];

    // Read ports
    assign rs1_data = (rs1_address == '0) ? '0 : registers[rs1_address];
    assign rs2_data = (rs2_address == '0) ? '0 : registers[rs2_address];
    assign debug_data = (debug_address == '0) ? '0 : registers[debug_address];

    // Write port
    always_ff @(posedge clk) begin
        if (write_enable && (rd_address != '0)) begin
            registers[rd_address] <= rd_data;
        end
    end

endmodule
