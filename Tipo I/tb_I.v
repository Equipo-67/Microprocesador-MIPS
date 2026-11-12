`timescale 1ns/1ps
// Testbench 2: tipo R + tipo I (autocontenido, sin asm.vh)
// Algoritmo: suma de un arreglo de 5 elementos (en memoria de datos) con un ciclo
//   r1 = puntero (0), r2 = 4 (paso), r3 = 20 (fin), r4 = suma
module tb_I;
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
    dut.rf.regs[2] = 4;  dut.rf.regs[3] = 20;
    dut.dm.mem[0] = 10; dut.dm.mem[1] = 20; dut.dm.mem[2] = 30;
    dut.dm.mem[3] = 40; dut.dm.mem[4] = 50; dut.dm.mem[6] = 99;
    n = 0;
    emit(I_type(OP_LW, 1, 5, 16'd0));          //  0 L: lw  $5,0($1)
    emit(NOP); emit(NOP);                      //  1-2
    emit(R_type(F_ADD, 4, 5, 4));              //  3    add $4,$4,$5
    emit(R_type(F_ADD, 1, 2, 1));              //  4    add $1,$1,$2
    emit(NOP); emit(NOP);                      //  5-6
    emit(R_type(F_SLT, 1, 3, 6));              //  7    slt $6,$1,$3
    emit(NOP); emit(NOP);                      //  8-9
    emit(I_type(OP_BNE, 6, 0, -16'sd11));      // 10    bne $6,$0,L
    emit(I_type(OP_SW, 0, 4, 16'd20));         // 11    sw  $4,20($0)   (mem[5]=suma)
    emit(I_type(OP_SLTI, 4, 7, 16'd200));      // 12    slti $7,$4,200
    emit(NOP); emit(NOP);                      // 13-14
    emit(I_type(OP_BGTZ, 7, 0, 16'd1));        // 15    bgtz $7,+1 (salta la 16)
    emit(I_type(OP_SW, 0, 0, 16'd24));         // 16    sw $0,24($0)  (no debe ejecutarse)
    emit(I_type(OP_SW, 0, 7, 16'd28));         // 17    sw $7,28($0)  (mem[7]=1)
    emit(I_type(OP_BEQ, 0, 0, -16'sd1));       // 18    beq $0,$0,fin (se queda aqui)
    #20 rst = 0;
    #2000;
    $display("=== Resultados tipo I ===");
    $display("  suma  mem[5] = %0d (esperado 150)", dut.dm.mem[5]);
    $display("  mem[6] = %0d (esperado 99: bgtz salto la sw)", dut.dm.mem[6]);
    $display("  mem[7] = %0d (esperado 1)", dut.dm.mem[7]);
    show_reg(1); show_reg(4); show_reg(6); show_reg(7);
    $finish;
  end
endmodule
