
// ALU de 32 bits + decodificador de control de la ALU
module alu(input [31:0] a, b, input [3:0] ctl, output reg [31:0] y, output zero);
  always @(*) begin
    case (ctl)
      4'b0000: y = a & b;                                  // and
      4'b0001: y = a | b;                                  // or
      4'b0010: y = a + b;                                  // add (add, lw, sw)
      4'b0110: y = a - b;                                  // sub (sub, beq, bne)
      4'b0111: y = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // slt, slti
      default: y = 32'd0;
    endcase
  end
  assign zero = (y == 32'd0);
endmodule

// ALUOp: 00=suma, 01=resta, 10=tipo R (usa funct), 11=slt (slti)
module alu_control(input [1:0] aluop, input [5:0] funct, output reg [3:0] ctl);
  always @(*) begin
    case (aluop)
      2'b00: ctl = 4'b0010;
      2'b01: ctl = 4'b0110;
      2'b11: ctl = 4'b0111;
      default: case (funct)               // 2'b10 -> tipo R
        6'h20:   ctl = 4'b0010;           // add
        6'h22:   ctl = 4'b0110;           // sub
        6'h24:   ctl = 4'b0000;           // and
        6'h25:   ctl = 4'b0001;           // or
        6'h2A:   ctl = 4'b0111;           // slt
        default: ctl = 4'b0010;           // nop (sll 0,0,0) -> inofensivo
      endcase
    endcase
  end
endmodule
