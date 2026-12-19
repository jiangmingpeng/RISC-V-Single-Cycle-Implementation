module Data_Mem #(parameter MEM_DEPTH = 1024, parameter MEM_WIDTH = 32 )(
    input clk , rst , WE , 
    input [31:0] A , WD ,
    output reg [31:0] RD
);
reg [MEM_WIDTH-1:0] RAM [MEM_DEPTH-1:0]; //地址宽度与存储器位宽相同
//定义 RAM 中预初始化的元素
initial begin 
    $readmemh("D_Mem.dat",RAM);
end
//读操作
always @(*) begin
    if(~rst)
        RD = 0;
    else
        RD = RAM[A[31:0]>>2] ; //为什么取 PC 的 [11:2]？
                            //PC 是按字节编址的，与存储器的字地址不同
                            //PC 每增加 4，存储器地址才增加 1
                            //所以要把 PC 除以 4（右移 2 位）得到存储器地址
                            //只取 11 位是为了不让存储器太大
end
//写操作
always @ (posedge clk) begin
    if (WE) 
        RAM[A[31:0]>>2] <= WD ;
end 
endmodule