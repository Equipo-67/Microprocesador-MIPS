// VERSION 3: tipo R + tipo I + tipo J (j)  -> set completo
module control_unit(input [5:0] op,
  output reg reg_dst, alu_src, mem_to_reg, reg_write, mem_read, mem_write,
             branch_eq, branch_ne, branch_gtz, jump,
  output reg [1:0] alu_op);
  always @(*) begin
    {reg_dst, alu_src, mem_to_reg, reg_write, mem_read, mem_write,
     branch_eq, branch_ne, branch_gtz, jump} = 10'b0;
    alu_op = 2'b00;
    case (op)
      6'b000000: begin reg_dst = 1; reg_write = 1; alu_op = 2'b10; end               // R
      6'b100011: begin alu_src = 1; mem_to_reg = 1; reg_write = 1; mem_read = 1; end // lw
      6'b101011: begin alu_src = 1; mem_write = 1; end                               // sw
      6'b001010: begin alu_src = 1; reg_write = 1; alu_op = 2'b11; end               // slti
      6'b000100: begin branch_eq  = 1; alu_op = 2'b01; end                           // beq
      6'b000101: begin branch_ne  = 1; alu_op = 2'b01; end                           // bne
      6'b000111: begin branch_gtz = 1; alu_op = 2'b01; end                           // bgtz
      6'b000010: begin jump = 1; end                                                 // j
      default: ;
    endcase
  end
endmodule
