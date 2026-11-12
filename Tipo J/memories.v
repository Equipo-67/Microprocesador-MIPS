// Banco de registros: lectura asincrona, escritura en flanco de BAJADA
// (asi la etapa ID lee en el mismo ciclo lo que WB escribe a medio ciclo)
module regfile(input clk, we, input [4:0] wa, ra1, ra2, input [31:0] wd,
               output [31:0] rd1, rd2);
  reg [31:0] regs [0:31];
  integer i;
  initial for (i = 0; i < 32; i = i + 1) regs[i] = 32'd0;
  assign rd1 = (ra1 == 5'd0) ? 32'd0 : regs[ra1];
  assign rd2 = (ra2 == 5'd0) ? 32'd0 : regs[ra2];
  always @(negedge clk) if (we && wa != 5'd0) regs[wa] <= wd;
endmodule

// Memoria de instrucciones (256 palabras, direccionada por bytes)
module imem(input [31:0] addr, output [31:0] instr);
  reg [31:0] mem [0:255];
  integer i;
  initial for (i = 0; i < 256; i = i + 1) mem[i] = 32'd0;   // 0 = nop
  assign instr = mem[addr[9:2]];
endmodule

// Memoria de datos (256 palabras)
module dmem(input clk, we, re, input [31:0] addr, wd, output [31:0] rd);
  reg [31:0] mem [0:255];
  integer i;
  initial for (i = 0; i < 256; i = i + 1) mem[i] = 32'd0;
  assign rd = re ? mem[addr[9:2]] : 32'd0;
  always @(posedge clk) if (we) mem[addr[9:2]] <= wd;
endmodule


