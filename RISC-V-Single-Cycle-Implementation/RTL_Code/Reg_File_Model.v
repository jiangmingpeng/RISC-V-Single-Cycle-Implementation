module Reg_File_Model(
    input clk , WE3 ,
    input [4:0] A1 , A2 , A3 , //A1、A2 是读寄存器地址，A3 是目标寄存器地址
    input [31:0] WD3 , // WD3 是写入数据，将写入 A3 指定的寄存器
    output [31:0] RD1 , RD2 //A1 和 A2 的内容（rs1、rs2）
);
//声明寄存器堆
reg [31:0] registers [31:0];
initial begin 
    $readmemh("Registers.dat",registers);
end
//已注释：reg [31:0] write_reg ; //在时钟边沿从 Result 写入数据的寄存器

//读操作是组合逻辑，写操作是时序逻辑
//选择 RD1（rs1）；x0 恒为 0
assign RD1 = (A1 == 5'd0) ? 32'd0 : registers[A1];
//选择 RD2（rs2）；x0 恒为 0
assign RD2 = (A2 == 5'd0) ? 32'd0 : registers[A2];
//选择要写入的寄存器（rd）
//写操作是时序逻辑，x0 不允许写入
always @ (posedge clk ) begin
    if (WE3 && (A3 != 5'd0))
        registers[A3] <= WD3 ;
end
endmodule