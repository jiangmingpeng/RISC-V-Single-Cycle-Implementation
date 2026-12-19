module Extention_Unit(
    input [1:0] ImmSrc ,
    input [31:7] Instr ,
    output reg [31:0] ImmExt
);
always @(*) begin
    case (ImmSrc)  
        2'b00 : ImmExt = {{20{Instr[31]}}, Instr[31:20]} ; //符号扩展（I 型）
        2'b01 : ImmExt = {{20{Instr[31]}}, Instr[31:25], Instr[11:7]} ; //（S 型）
        2'b10 : ImmExt = {{20{Instr[31]}}, Instr[7], Instr[30:25], Instr[11:8], 1'b0} ; //末尾补 0，使新 PC 字对齐，相当于左移 1 位（beq）
        2'b11 : ImmExt = {{12{Instr[31]}}, Instr[19:12], Instr[20], Instr[30:21], 1'b0} ; //末尾补 0，使新 PC 字对齐，相当于左移 1 位（J 型）
        default : ImmExt = {{20{Instr[31]}}, Instr[31:20]} ; //默认按 I 型处理
    endcase
end
endmodule