module PC_clk(            
    input clk , rst ,
    input [31:0] PCNext ,
    output reg [31:0] PC
);
//本模块是设计的第一个模块，在每个时钟上升沿更新 PC
always @(posedge clk) begin
    if (~rst) //同步复位，低电平有效
        PC <= 0 ;
    else 
        PC <= PCNext;
end
endmodule