// VERSION 1: solo tipo R (add, sub, and, or, slt) + nop
module control_unit(input [5:0] op,
  output reg reg_dst, alu_src, mem_to_reg, reg_write, mem_read, mem_write,
             branch_eq, branch_ne, branch_gtz, jump,
  output reg [1:0] alu_op);
  always @(*) begin
    {reg_dst, alu_src, mem_to_reg, reg_write, mem_read, mem_write,
     branch_eq, branch_ne, branch_gtz, jump} = 10'b0;
    alu_op = 2'b00;
    case (op)
      6'b000000: begin reg_dst = 1; reg_write = 1; alu_op = 2'b10; end // tipo R / nop
      default: ;                                                       // no soportada = nop
    endcase
  end
endmodule
