`timescale 1ns/1ps
// Testbench 1: tipo R (autocontenido, sin asm.vh)
module tb_R;
  reg clk = 0, rst = 1;
  mips_pipeline dut(.clk(clk), .rst(rst));
  always #5 clk = ~clk;

  // ---------- Mini-ensamblador ----------
  localparam OP_LW=6'h23, OP_SW=6'h2B, OP_SLTI=6'h0A, OP_BEQ=6'h04,
             OP_BNE=6'h05, OP_BGTZ=6'h07, OP_J=6'h02;
  localparam F_ADD=6'h20, F_SUB=6'h22, F_AND=6'h24, F_OR=6'h25, F_SLT=6'h2A;
  localparam NOP = 32'h0000_0000;

  function [31:0] R_type; input [5:0] funct; input [4:0] rs, rt, rd;
    R_type = {6'd0, rs, rt, rd, 5'd0, funct};
  endfunction
  function [31:0] I_type; input [5:0] op; input [4:0] rs, rt; input [15:0] imm;
    I_type = {op, rs, rt, imm};
  endfunction
  function [31:0] J_type; input [5:0] op; input [25:0] target;
    J_type = {op, target};
  endfunction

  integer n;
  task emit; input [31:0] w;
    begin dut.im.mem[n] = w; n = n + 1; end
  endtask
  task show_reg; input integer r;
    $display("  $%0d = %0d", r, $signed(dut.rf.regs[r]));
  endtask

  // ---------- Programa de prueba ----------
  initial begin
    #1;
    dut.rf.regs[1] = 5;  dut.rf.regs[2] = 3;
    n = 0;
    emit(R_type(F_ADD, 1, 2, 3));   // add $3,$1,$2  -> 8
    emit(R_type(F_SUB, 1, 2, 4));   // sub $4,$1,$2  -> 2
    emit(R_type(F_AND, 1, 2, 5));   // and $5,$1,$2  -> 1
    emit(R_type(F_OR , 1, 2, 6));   // or  $6,$1,$2  -> 7
    emit(R_type(F_SLT, 2, 1, 7));   // slt $7,$2,$1  -> 1
    emit(NOP);
    emit(NOP);
    emit(R_type(F_ADD, 3, 4, 8));   // add $8,$3,$4  -> 10
    #20 rst = 0;
    #300;
    $display("=== Resultados tipo R (esperado: 8 2 1 7 1 10) ===");
    show_reg(3); show_reg(4); show_reg(5); show_reg(6); show_reg(7); show_reg(8);
    $finish;
  end
endmodule