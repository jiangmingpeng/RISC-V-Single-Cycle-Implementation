module RISC_V_Wrapper(
    input rst , clk ,
    output [31:0] PCNext
);
    //本模块负责把所有部件连接在一起
    //下面按原理图的分区逐一说明
    wire Zero ;
    //wire [31:0] PCNext ; //第二个二选一多路选择器的输出
    wire [31:0] Result ; //三选一多路选择器的输出
    //这几个 wire 既是某些模块的输入又是另一些模块的输出，所以必须在顶层声明，以免组合逻辑顺序出错


    //第 1 部分：PC 寄存器（时钟）、指令存储器和 Adder4（PC+4 加法器）
    wire [31:0] PC ;
    PC_clk S1_1 (clk , rst , PCNext , PC) ;

    wire [31:0] Instr ; //从指令存储器取出的指令
    Inst_Memory S1_2 (rst , PC , Instr);

    wire [31:0] PCPlus4 ; //Adder4 的结果
    Adder4 S1_3 (PC , PCPlus4);


    //第 2 部分：控制单元、寄存器堆和立即数扩展单元
    wire PCSrc , MemWrite , ALUSrc , RegWrite , Jump , Branch ;
    wire [1:0] ImmSrc , ResultSrc ;
    wire [2:0] ALUControl ;
    Control_Unit S2_1 (
        .OP(Instr[6:0]) , .funct3(Instr[14:12]) , .funct7(Instr[30]) , .Zero(Zero) ,
        .PCSrc(PCSrc) , .MemWrite(MemWrite) , .ALUSrc(ALUSrc) , .RegWrite(RegWrite) ,
        .Jump(Jump) , .Branch(Branch) , .ImmSrc(ImmSrc) , .ResultSrc(ResultSrc) ,
        .ALUControl(ALUControl)) ;

    wire [31:0] Reg1_out , Reg2_out ; //RD1 和 RD2 的输出线
    /*已停用的旧寄存器堆实例（Reg_file），现改用下面的 Reg_File_Model：
    Reg_file S2_2 (
        .A1(Instr[19:15]) , .A2(Instr[24:20]) , .A3(Instr[11:7]) , .WD3(Result) ,
        .WE3(RegWrite) , .clk(clk) , .rst(rst) , .RD1(Reg1_out) , .RD2(Reg2_out)
    );*/
    Reg_File_Model S2_2 (
        .A1(Instr[19:15]) , .A2(Instr[24:20]) , .A3(Instr[11:7]) , .WD3(Result) ,
        .WE3(RegWrite) , .clk(clk) , .RD1(Reg1_out) , .RD2(Reg2_out)
    );

    wire [31:0] ImmExt ;
    Extention_Unit S2_3 (
        .Instr(Instr[31:7]) , .ImmSrc(ImmSrc) , .ImmExt(ImmExt)
    );


    //第 3 部分：二选一多路选择器、ALU 和 Adder_PC（PC 跳转加法器）
    wire [31:0] SrcB ; //第一个二选一多路选择器的输出
    Mux2_1 S3_1 (Reg2_out , ImmExt , ALUSrc , SrcB);

    wire [31:0] ALUResult ;
    ALU S3_2 (Reg1_out , SrcB , ALUControl , Zero , ALUResult);

    wire [31:0] PCTarget ; //Adder_PC 的输出
    Adder_PC S3_3 (PC , ImmExt , PCTarget );


    //第 4 部分：数据存储器、三选一多路选择器和二选一多路选择器
    wire [31:0] ReadData ;
    Data_Mem S4_1 (
        clk , rst , MemWrite , ALUResult , Reg2_out , ReadData
    );

    Mux3_1 S4_2 (ALUResult , ReadData , PCPlus4 , ResultSrc , Result);

    Mux2_1 S4_3 (PCPlus4 , PCTarget , PCSrc , PCNext );

endmodule
