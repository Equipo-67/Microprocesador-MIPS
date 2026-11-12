// MIPS 32 bits segmentado (5 etapas): IF | ID | EX | MEM | WB
// - Salto (j) se resuelve en ID  -> limpia IF/ID
// - Branch (beq/bne/bgtz) se resuelve en MEM (como el datapath de las diapositivas)
//   -> limpia IF/ID, ID/EX y EX/MEM
// - Sin unidad de riesgos: el programa debe dejar 2 nop entre instrucciones dependientes
module mips_pipeline(input clk, rst);

  // ---------------- IF ----------------
  reg  [31:0] pc;
  wire [31:0] pc4_if = pc + 32'd4;
  wire [31:0] instr_if;
  wire        pcsrc, jump_id;
  wire [31:0] btarget, jtarget;

  imem im(.addr(pc), .instr(instr_if));

  always @(posedge clk)
    if (rst)         pc <= 32'd0;
    else if (pcsrc)  pc <= btarget;     // branch tomado (prioridad)
    else if (jump_id) pc <= jtarget;    // salto
    else             pc <= pc4_if;

  wire [31:0] pc4_id, instr_id;
  if_id b_ifid(.clk(clk), .rst(rst), .flush(pcsrc | jump_id),
               .pc4_i(pc4_if), .instr_i(instr_if), .pc4_o(pc4_id), .instr_o(instr_id));

  // ---------------- ID ----------------
  wire reg_dst, alu_src, mem_to_reg, reg_write, mem_read, mem_write;
  wire b_eq, b_ne, b_gtz, jump;
  wire [1:0] alu_op;

  control_unit cu(.op(instr_id[31:26]), .reg_dst(reg_dst), .alu_src(alu_src),
                  .mem_to_reg(mem_to_reg), .reg_write(reg_write), .mem_read(mem_read),
                  .mem_write(mem_write), .branch_eq(b_eq), .branch_ne(b_ne),
                  .branch_gtz(b_gtz), .jump(jump), .alu_op(alu_op));

  wire        wb_we;
  wire [4:0]  wb_dest;
  wire [31:0] wb_data, rd1_id, rd2_id;
  wire [31:0] imm_id = {{16{instr_id[15]}}, instr_id[15:0]};

  regfile rf(.clk(clk), .we(wb_we), .wa(wb_dest), .wd(wb_data),
             .ra1(instr_id[25:21]), .ra2(instr_id[20:16]), .rd1(rd1_id), .rd2(rd2_id));

  assign jump_id = jump;
  assign jtarget = {pc4_id[31:28], instr_id[25:0], 2'b00};

  wire [10:0] ctrl_id = {reg_write, mem_to_reg, mem_read, mem_write,
                         b_eq, b_ne, b_gtz, reg_dst, alu_src, alu_op};
  wire [10:0] ctrl_ex;
  wire [31:0] pc4_ex, rd1_ex, rd2_ex, imm_ex;
  wire [4:0]  rt_ex, rd_ex;

  id_ex b_idex(.clk(clk), .rst(rst), .flush(pcsrc), .ctrl_i(ctrl_id),
               .pc4_i(pc4_id), .rd1_i(rd1_id), .rd2_i(rd2_id), .imm_i(imm_id),
               .rt_i(instr_id[20:16]), .rd_i(instr_id[15:11]),
               .ctrl_o(ctrl_ex), .pc4_o(pc4_ex), .rd1_o(rd1_ex), .rd2_o(rd2_ex),
               .imm_o(imm_ex), .rt_o(rt_ex), .rd_o(rd_ex));

  // ---------------- EX ----------------
  wire        reg_dst_ex = ctrl_ex[3];
  wire        alu_src_ex = ctrl_ex[2];
  wire [1:0]  alu_op_ex  = ctrl_ex[1:0];
  wire [3:0]  alu_ctl;
  wire [31:0] alu_b = alu_src_ex ? imm_ex : rd2_ex;
  wire [31:0] alu_y;
  wire        zero_ex;
  wire        gtz_ex = ~rd1_ex[31] & (|rd1_ex);                // rs > 0 (para bgtz)
  wire [31:0] btarget_ex = pc4_ex + {imm_ex[29:0], 2'b00};
  wire [4:0]  dest_ex = reg_dst_ex ? rd_ex : rt_ex;

  alu_control ac(.aluop(alu_op_ex), .funct(imm_ex[5:0]), .ctl(alu_ctl));
  alu         u_alu(.a(rd1_ex), .b(alu_b), .ctl(alu_ctl), .y(alu_y), .zero(zero_ex));

  wire [6:0]  ctrl_mem;
  wire [31:0] alu_mem, wdata_mem;
  wire        zero_mem, gtz_mem;
  wire [4:0]  dest_mem;

  ex_mem b_exmem(.clk(clk), .rst(rst), .flush(pcsrc), .ctrl_i(ctrl_ex[10:4]),
                 .btarget_i(btarget_ex), .alu_i(alu_y), .wdata_i(rd2_ex),
                 .zero_i(zero_ex), .gtz_i(gtz_ex), .dest_i(dest_ex),
                 .ctrl_o(ctrl_mem), .btarget_o(btarget), .alu_o(alu_mem),
                 .wdata_o(wdata_mem), .zero_o(zero_mem), .gtz_o(gtz_mem), .dest_o(dest_mem));

  // ---------------- MEM ----------------
  // ctrl_mem = {RegWrite, MemtoReg, MemRead, MemWrite, BEq, BNe, BGtz}
  wire [31:0] rdata_mem;
  dmem dm(.clk(clk), .we(ctrl_mem[3]), .re(ctrl_mem[4]), .addr(alu_mem),
          .wd(wdata_mem), .rd(rdata_mem));

  assign pcsrc = (ctrl_mem[2] &  zero_mem) |     // beq
                 (ctrl_mem[1] & ~zero_mem) |     // bne
                 (ctrl_mem[0] &  gtz_mem);       // bgtz

  wire [1:0]  ctrl_wb;
  wire [31:0] rdata_wb, alu_wb;

  mem_wb b_memwb(.clk(clk), .rst(rst), .ctrl_i(ctrl_mem[6:5]), .rdata_i(rdata_mem),
                 .alu_i(alu_mem), .dest_i(dest_mem),
                 .ctrl_o(ctrl_wb), .rdata_o(rdata_wb), .alu_o(alu_wb), .dest_o(wb_dest));

  // ---------------- WB ----------------
  assign wb_we   = ctrl_wb[1];
  assign wb_data = ctrl_wb[0] ? rdata_wb : alu_wb;

endmodule


