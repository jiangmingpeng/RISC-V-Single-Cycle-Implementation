module RISC_V_tb();
reg rst , clk ;
wire [31:0] PCNext, Result, Instr, PCPlus4, Reg1_out, Reg2_out, ImmExt, SrcB, ALUResult, PCTarget, ReadData;
wire [2:0] ALUControl;
wire [1:0] ImmSrc , ResultSrc;
wire PCSrc , MemWrite , ALUSrc , RegWrite , Jump , Branch, Zero ;

RISC_V_Wrapper dut(rst , clk,  PCNext);
initial begin
    clk = 0;
    forever #10 clk = ~clk; // 20ns 周期的时钟
end
initial begin
    //说明测试场景
    //x0 的值始终为 0
    //x9 初始值为 4，与立即数 -4 相加后得到地址 0
    //地址 0 处的值为 9，会被写入 x6
    //对应汇编文件 assembly_scenario.asm
    //x5 初始值为 6
    rst = 0;
    #20 ;
    rst = 1;
    //此后 PC 会自动递增并执行程序，只需等待
    //注意：各条指令的机器码定义在 Inst_Mem.dat 中
    #160;
    $stop;
end
endmodule