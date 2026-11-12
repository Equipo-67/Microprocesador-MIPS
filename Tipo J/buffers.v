// Registros de segmentacion (buffers del pipeline). Reset/flush -> burbuja (todo 0)

module if_id(input clk, rst, flush, input [31:0] pc4_i, instr_i,
             output reg [31:0] pc4_o, instr_o);
  always @(posedge clk)
    if (rst | flush) begin pc4_o <= 0; instr_o <= 0; end
    else begin pc4_o <= pc4_i; instr_o <= instr_i; end
endmodule

// ctrl = {RegWrite, MemtoReg, MemRead, MemWrite, BEq, BNe, BGtz, RegDst, ALUSrc, ALUOp[1:0]}
module id_ex(input clk, rst, flush, input [10:0] ctrl_i,
             input [31:0] pc4_i, rd1_i, rd2_i, imm_i, input [4:0] rt_i, rd_i,
             output reg [10:0] ctrl_o, output reg [31:0] pc4_o, rd1_o, rd2_o, imm_o,
             output reg [4:0] rt_o, rd_o);
  always @(posedge clk)
    if (rst | flush) begin
      ctrl_o <= 0; pc4_o <= 0; rd1_o <= 0; rd2_o <= 0; imm_o <= 0; rt_o <= 0; rd_o <= 0;
    end else begin
      ctrl_o <= ctrl_i; pc4_o <= pc4_i; rd1_o <= rd1_i; rd2_o <= rd2_i;
      imm_o <= imm_i; rt_o <= rt_i; rd_o <= rd_i;
    end
endmodule

// ctrl = {RegWrite, MemtoReg, MemRead, MemWrite, BEq, BNe, BGtz}
module ex_mem(input clk, rst, flush, input [6:0] ctrl_i,
              input [31:0] btarget_i, alu_i, wdata_i, input zero_i, gtz_i, input [4:0] dest_i,
              output reg [6:0] ctrl_o, output reg [31:0] btarget_o, alu_o, wdata_o,
              output reg zero_o, gtz_o, output reg [4:0] dest_o);
  always @(posedge clk)
    if (rst | flush) begin
      ctrl_o <= 0; btarget_o <= 0; alu_o <= 0; wdata_o <= 0; zero_o <= 0; gtz_o <= 0; dest_o <= 0;
    end else begin
      ctrl_o <= ctrl_i; btarget_o <= btarget_i; alu_o <= alu_i; wdata_o <= wdata_i;
      zero_o <= zero_i; gtz_o <= gtz_i; dest_o <= dest_i;
    end
endmodule

// ctrl = {RegWrite, MemtoReg}
module mem_wb(input clk, rst, input [1:0] ctrl_i, input [31:0] rdata_i, alu_i, input [4:0] dest_i,
              output reg [1:0] ctrl_o, output reg [31:0] rdata_o, alu_o, output reg [4:0] dest_o);
  always @(posedge clk)
    if (rst) begin ctrl_o <= 0; rdata_o <= 0; alu_o <= 0; dest_o <= 0; end
    else begin ctrl_o <= ctrl_i; rdata_o <= rdata_i; alu_o <= alu_i; dest_o <= dest_i; end
endmodule



