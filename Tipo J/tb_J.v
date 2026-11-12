`timescale 1ns/1ps
// Testbench 3: R + I + J (set completo, autocontenido, sin asm.vh)
// Algoritmo: serie de Fibonacci (8 terminos) guardada en memoria usando j como ciclo
//   r1=a=0, r2=b=1, r4=puntero=0, r5=4, r6=32 (fin)
module tb_J;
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

  integer k;

  // ---------- Programa de prueba ----------
  initial begin
    #1;
    dut.rf.regs[2] = 1; dut.rf.regs[5] = 4; dut.rf.regs[6] = 32;
    n = 0;
    emit(I_type(OP_SW, 4, 1, 16'd0));          //  0 L: sw  $1,0($4)      mem[p]=a
    emit(R_type(F_ADD, 1, 2, 7));              //  1    add $7,$1,$2      t=a+b
    emit(R_type(F_ADD, 4, 5, 4));              //  2    add $4,$4,$5      p+=4
    emit(NOP);                                 //  3
    emit(R_type(F_ADD, 2, 0, 1));              //  4    add $1,$2,$0      a=b
    emit(R_type(F_ADD, 7, 0, 2));              //  5    add $2,$7,$0      b=t
    emit(NOP); emit(NOP);                      //  6-7
    emit(R_type(F_SLT, 4, 6, 8));              //  8    slt $8,$4,$6      p<fin ?
    emit(NOP); emit(NOP);                      //  9-10
    emit(I_type(OP_BEQ, 8, 0, 16'd1));         // 11    beq $8,$0,fin
    emit(J_type(OP_J, 26'd0));                 // 12    j L
    emit(I_type(OP_SW, 0, 1, 16'd40));         // 13 fin: sw $1,40($0)    mem[10]=a
    emit(I_type(OP_BEQ, 0, 0, -16'sd1));       // 14    halt
    #20 rst = 0;
    #4000;
    $display("=== Fibonacci (esperado 0 1 1 2 3 5 8 13, mem[10]=21) ===");
    for (k = 0; k < 8; k = k + 1) $display("  mem[%0d] = %0d", k, dut.dm.mem[k]);
    $display("  mem[10] = %0d", dut.dm.mem[10]);
    $finish;
  end
endmodule
