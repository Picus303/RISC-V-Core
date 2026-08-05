// Generated from config/compressed.toml. Do not edit.
//
// Traduit une instruction compressée en son équivalent pleine largeur. Le
// décodeur du cœur reste ainsi inchangé : il ne voit jamais d'encodage court.
module compressed_expander (
    input  logic [16-1:0] compressed,
    output logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction,
    output logic illegal_instruction
);
    always_comb begin
        instruction = '0;
        illegal_instruction = 1'b1;
        if (1'b0) begin end
        else if ((compressed & 16'hffff) == 16'h9002) begin
            instruction = 32'h00100073;
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hf07f) == 16'h9002) begin
            instruction = 32'h00000067;
            instruction[11:7] = 5'd1;
            instruction[19:15] = compressed[11:7];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hf07f) == 16'h8002) begin
            instruction = 32'h00000067;
            instruction[11:7] = 5'd0;
            instruction[19:15] = compressed[11:7];
            illegal_instruction = (compressed[11:7] == '0);
        end
        else if ((compressed & 16'hef83) == 16'h6101) begin
            instruction = 32'h00000013;
            instruction[11:7] = 5'd2;
            instruction[19:15] = 5'd2;
            instruction[24] = compressed[6];
            instruction[25] = compressed[2];
            instruction[26] = compressed[5];
            instruction[28:27] = compressed[4:3];
            instruction[31:29] = {3{compressed[12]}};
            illegal_instruction = ({compressed[12], compressed[6], compressed[5], compressed[4:3], compressed[2]} == '0);
        end
        else if ((compressed & 16'he003) == 16'h0000) begin
            instruction = 32'h00000013;
            instruction[11:7] = {2'd1, compressed[4:2]};
            instruction[19:15] = 5'd2;
            instruction[22] = compressed[6];
            instruction[23] = compressed[5];
            instruction[25:24] = compressed[12:11];
            instruction[29:26] = compressed[10:7];
            illegal_instruction = ({compressed[12:11], compressed[10:7], compressed[6], compressed[5]} == '0);
        end
        else if ((compressed & 16'he003) == 16'h0001) begin
            instruction = 32'h00000013;
            instruction[11:7] = compressed[11:7];
            instruction[19:15] = compressed[11:7];
            instruction[24:20] = compressed[6:2];
            instruction[31:25] = {7{compressed[12]}};
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'h4001) begin
            instruction = 32'h00000013;
            instruction[11:7] = compressed[11:7];
            instruction[19:15] = 5'd0;
            instruction[24:20] = compressed[6:2];
            instruction[31:25] = {7{compressed[12]}};
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'h6001) begin
            instruction = 32'h00000037;
            instruction[11:7] = compressed[11:7];
            instruction[16:12] = compressed[6:2];
            instruction[31:17] = {15{compressed[12]}};
            illegal_instruction = ({compressed[12], compressed[6:2]} == '0);
        end
        else if ((compressed & 16'hec03) == 16'h8801) begin
            instruction = 32'h00007013;
            instruction[11:7] = {2'd1, compressed[9:7]};
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = compressed[6:2];
            instruction[31:25] = {7{compressed[12]}};
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hf003) == 16'h0002) begin
            instruction = 32'h00001013;
            instruction[11:7] = compressed[11:7];
            instruction[19:15] = compressed[11:7];
            instruction[24:20] = compressed[6:2];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hfc03) == 16'h8001) begin
            instruction = 32'h00005013;
            instruction[11:7] = {2'd1, compressed[9:7]};
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = compressed[6:2];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hfc03) == 16'h8401) begin
            instruction = 32'h40005013;
            instruction[11:7] = {2'd1, compressed[9:7]};
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = compressed[6:2];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hf003) == 16'h8002) begin
            instruction = 32'h00000033;
            instruction[11:7] = compressed[11:7];
            instruction[19:15] = 5'd0;
            instruction[24:20] = compressed[6:2];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hf003) == 16'h9002) begin
            instruction = 32'h00000033;
            instruction[11:7] = compressed[11:7];
            instruction[19:15] = compressed[11:7];
            instruction[24:20] = compressed[6:2];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hfc63) == 16'h8c01) begin
            instruction = 32'h40000033;
            instruction[11:7] = {2'd1, compressed[9:7]};
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = {2'd1, compressed[4:2]};
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hfc63) == 16'h8c21) begin
            instruction = 32'h00004033;
            instruction[11:7] = {2'd1, compressed[9:7]};
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = {2'd1, compressed[4:2]};
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hfc63) == 16'h8c41) begin
            instruction = 32'h00006033;
            instruction[11:7] = {2'd1, compressed[9:7]};
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = {2'd1, compressed[4:2]};
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'hfc63) == 16'h8c61) begin
            instruction = 32'h00007033;
            instruction[11:7] = {2'd1, compressed[9:7]};
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = {2'd1, compressed[4:2]};
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'h4000) begin
            instruction = 32'h00002003;
            instruction[11:7] = {2'd1, compressed[4:2]};
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[22] = compressed[6];
            instruction[25:23] = compressed[12:10];
            instruction[26] = compressed[5];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'hc000) begin
            instruction = 32'h00002023;
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = {2'd1, compressed[4:2]};
            instruction[9] = compressed[6];
            instruction[11:10] = compressed[11:10];
            instruction[25] = compressed[12];
            instruction[26] = compressed[5];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'h4002) begin
            instruction = 32'h00002003;
            instruction[11:7] = compressed[11:7];
            instruction[19:15] = 5'd2;
            instruction[24:22] = compressed[6:4];
            instruction[25] = compressed[12];
            instruction[27:26] = compressed[3:2];
            illegal_instruction = (compressed[11:7] == '0);
        end
        else if ((compressed & 16'he003) == 16'hc002) begin
            instruction = 32'h00002023;
            instruction[19:15] = 5'd2;
            instruction[24:20] = compressed[6:2];
            instruction[11:9] = compressed[11:9];
            instruction[25] = compressed[12];
            instruction[27:26] = compressed[8:7];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'ha001) begin
            instruction = 32'h0000006f;
            instruction[11:7] = 5'd0;
            instruction[20:12] = {9{compressed[12]}};
            instruction[23:21] = compressed[5:3];
            instruction[24] = compressed[11];
            instruction[25] = compressed[2];
            instruction[26] = compressed[7];
            instruction[27] = compressed[6];
            instruction[29:28] = compressed[10:9];
            instruction[30] = compressed[8];
            instruction[31] = compressed[12];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'h2001) begin
            instruction = 32'h0000006f;
            instruction[11:7] = 5'd1;
            instruction[20:12] = {9{compressed[12]}};
            instruction[23:21] = compressed[5:3];
            instruction[24] = compressed[11];
            instruction[25] = compressed[2];
            instruction[26] = compressed[7];
            instruction[27] = compressed[6];
            instruction[29:28] = compressed[10:9];
            instruction[30] = compressed[8];
            instruction[31] = compressed[12];
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'hc001) begin
            instruction = 32'h00000063;
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = 5'd0;
            instruction[7] = compressed[12];
            instruction[9:8] = compressed[4:3];
            instruction[11:10] = compressed[11:10];
            instruction[25] = compressed[2];
            instruction[27:26] = compressed[6:5];
            instruction[31:28] = {4{compressed[12]}};
            illegal_instruction = 1'b0;
        end
        else if ((compressed & 16'he003) == 16'he001) begin
            instruction = 32'h00001063;
            instruction[19:15] = {2'd1, compressed[9:7]};
            instruction[24:20] = 5'd0;
            instruction[7] = compressed[12];
            instruction[9:8] = compressed[4:3];
            instruction[11:10] = compressed[11:10];
            instruction[25] = compressed[2];
            instruction[27:26] = compressed[6:5];
            instruction[31:28] = {4{compressed[12]}};
            illegal_instruction = 1'b0;
        end
    end
endmodule
