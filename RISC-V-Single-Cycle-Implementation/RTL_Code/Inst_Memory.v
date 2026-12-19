module Inst_Memory #(parameter MEM_DEPTH = 1024, parameter MEM_WIDTH = 32 )(
    input rst ,
    input [31:0] A ,  //A 是 PC
    output reg [31:0] RD  //RD 是取出的指令
);
//创建存储器数组
reg [MEM_WIDTH-1:0] ROM [MEM_DEPTH-1:0]; //地址宽度与存储器位宽相同
    //把指令写入存储器
    //注意：为了简化，把地址缩减到了 10 位
initial begin
    $readmemh("Inst_Mem.dat",ROM);
end
always @(*) begin
    if(~rst)
        RD = 0;
    else
        RD = ROM[A[31:0]>>2] ; //为什么取 PC 的 [11:2]？
                            //PC 是按字节编址的，与存储器的字地址不同
                            //PC 每增加 4，存储器地址才增加 1
                            //所以要把 PC 除以 4（右移 2 位）得到存储器地址
                            //只取 11 位是为了不让存储器太大
end
endmodule