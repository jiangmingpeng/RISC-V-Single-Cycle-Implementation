module ALU(
    input [31:0] SrcA , SrcB ,
    input [2:0] ALUControl ,
    output Zero ,
    output reg [31:0] ALUResult 
);
always @(*) begin
    case(ALUControl)
        3'b000 : ALUResult = SrcA + SrcB ; //加
        3'b001 : ALUResult = SrcA - SrcB ; //减
        3'b101 : begin  //slt（小于则置位）
            if ($signed(SrcA) < $signed(SrcB))
                ALUResult = 32'd1 ;
            else
                ALUResult = 0 ;
        end
        3'b011 : ALUResult = SrcA | SrcB ; //或
        3'b010 : ALUResult = SrcA & SrcB ; //与
        default : ALUResult = 0 ;
    endcase
end
assign Zero = (ALUResult == 0) ? 1 : 0 ;     //零标志
endmodule