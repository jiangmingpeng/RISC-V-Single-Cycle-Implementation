module Control_Unit(
    input [6:0] OP ,
    input [2:0] funct3 ,
    input funct7 , Zero ,
    output PCSrc ,
    output reg MemWrite , ALUSrc , RegWrite , Jump , Branch ,
    output reg [1:0] ImmSrc , ResultSrc , 
    output reg [2:0] ALUControl
);
reg [1:0] ALUOp ; //供 ALU 译码器使用
//主译码器
always @(*) begin
    case(OP)
        7'b0000011 : begin  //lw 指令
            RegWrite = 1;
            ImmSrc = 2'b00 ;
            ALUSrc = 1 ;
            MemWrite = 0 ;
            ResultSrc = 2'b01 ;
            Branch = 0 ;
            ALUOp = 2'b00 ;
            Jump = 0 ;
        end
        7'b0100011 : begin  //sw 指令
            RegWrite = 0;
            ImmSrc = 2'b01 ;
            ALUSrc = 1 ;
            MemWrite = 1 ;
            ResultSrc = 2'bxx ;
            Branch = 0 ;
            ALUOp = 2'b00 ;
            Jump = 0 ;
        end
        7'b0110011 : begin  //R 型指令
            RegWrite = 1;
            ImmSrc = 2'bxx ;
            ALUSrc = 0 ;
            MemWrite = 0 ;
            ResultSrc = 2'b00 ;
            Branch = 0 ;
            ALUOp = 2'b10 ;
            Jump = 0 ;
        end
        7'b1100011 : begin  //beq 指令
            RegWrite = 0;
            ImmSrc = 2'b10 ;
            ALUSrc = 0 ;
            MemWrite = 0 ;
            ResultSrc = 2'bxx ;
            Branch = 1 ;
            ALUOp = 2'b01 ;
            Jump = 0 ;
        end
        7'b0010011 : begin  //I 型指令（不含 load 指令）
            RegWrite = 1;
            ImmSrc = 2'b00 ;
            ALUSrc = 1 ;
            MemWrite = 0 ;
            ResultSrc = 2'b00 ;
            Branch = 0 ;
            ALUOp = 2'b10 ;
            Jump = 0 ;
        end
        7'b1101111 : begin  //jal 指令
            RegWrite = 1;
            ImmSrc = 2'b11 ;
            ALUSrc = 1'bx ;
            MemWrite = 0 ;
            ResultSrc = 2'b10 ;
            Branch = 0 ;
            ALUOp = 2'bxx ;
            Jump = 1 ;
        end 
        default : begin  //默认：无有效指令
            RegWrite = 0;
            ImmSrc = 2'b00 ;
            ALUSrc = 0 ;
            MemWrite = 0 ;
            ResultSrc = 2'b00 ;
            Branch = 0 ;
            ALUOp = 2'b00 ;
            Jump = 0 ;
        end
    endcase
end
//ALU 译码器
always @(*) begin
    case(ALUOp)
        2'b00 : ALUControl = 3'b000 ;  //加（lw、sw）
        2'b01 : ALUControl = 3'b001 ;  //减（beq）
        2'b10 : begin  //用于 R 型和 I 型指令
            case(funct3)
                3'b000 : begin 
                    if ({OP[5],funct7} == 2'b11)
                        ALUControl = 3'b001 ;  //减
                    else
                        ALUControl = 3'b000 ; //加
                end
                3'b010 : ALUControl = 3'b101 ; //slt（小于则置位）
                3'b110 : ALUControl = 3'b011 ; //or（或）
                3'b111 : ALUControl = 3'b010 ; //and（与）
                default : ALUControl = 3'b000 ; //默认按加法处理
            endcase
        end
        default : ALUControl = 3'b000 ; //默认按加法处理
    endcase
end
assign PCSrc = (Jump | (Branch & Zero)) ; //PCSrc 标志
endmodule