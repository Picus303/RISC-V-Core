        else if ((instruction & 32'h@mask@) == 32'h@match@) begin
            instruction_id = isa_pkg::INSN_@name@;
            instruction_format = isa_pkg::FORMAT_@format@;
            illegal_instruction = 1'b0;
        end

