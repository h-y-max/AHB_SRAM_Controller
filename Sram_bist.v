module Sram_bist
    #(
    parameter depth = 8192,
    parameter width = 8,
    parameter addr_width = $clog2(depth)
    )
    (
    input CLK,
    input csn,
    input w_en,
    input [addr_width-1:0] addr,
    input [width-1:0] din,
    output reg [width-1:0] dout
    );
    
    reg [width-1:0] mem [0:depth-1];

always@(posedge CLK)
        if(!csn) begin
            if(w_en)
                mem[addr]<=din;
            else 
                dout<=mem[addr];
        end
        else
            dout<={width{1'bx}};
endmodule

