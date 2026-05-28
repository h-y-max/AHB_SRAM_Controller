module Sram_core(
    input CLK,
    input [3:0]  bank0_csn,
    input [3:0]  bank1_csn,
    input sram_w_en,
    input [12:0] sram_addr_out,
    input [31:0] sram_wdata,   
    output [7:0] sram_q0,
    output [7:0] sram_q1,
    output [7:0] sram_q2,
    output [7:0] sram_q3,
    output [7:0] sram_q4,
    output [7:0] sram_q5,
    output [7:0] sram_q6,
    output [7:0] sram_q7
    );
//bank0
    Sram_bist bist_0 (
        .CLK(CLK),
        .csn(bank0_csn[0]),
        .w_en(sram_w_en),
        .addr(sram_addr_out[12:0]),
        .din(sram_wdata[7:0]),
        .dout(sram_q0)
    );
    Sram_bist bist_1 (
        .CLK(CLK),
        .csn(bank0_csn[1]),
        .w_en(sram_w_en),
        .addr(sram_addr_out[12:0]),
        .din(sram_wdata[15:8]),
        .dout(sram_q1)
    );
    Sram_bist bist_2 (
        .CLK(CLK),
        .csn(bank0_csn[2]),
        .w_en(sram_w_en),
        .addr(sram_addr_out[12:0]),
        .din(sram_wdata[23:16]),
        .dout(sram_q2)
    );
    Sram_bist bist_3 (
        .CLK(CLK),
        .csn(bank0_csn[3]),
        .w_en(sram_w_en),
        .addr(sram_addr_out[12:0]),
        .din(sram_wdata[31:24]),
        .dout(sram_q3)
    );
//bank1
    Sram_bist bist_4 (
        .CLK(CLK),
        .csn(bank1_csn[0]),
        .w_en(sram_w_en),
        .addr(sram_addr_out[12:0]),
        .din(sram_wdata[7:0]),
        .dout(sram_q4)
    );
    Sram_bist bist_5 (
        .CLK(CLK),
        .csn(bank1_csn[1]),
        .w_en(sram_w_en),
        .addr(sram_addr_out[12:0]),
        .din(sram_wdata[15:8]),
        .dout(sram_q5)
    );
    Sram_bist bist_6 (
        .CLK(CLK),
        .csn(bank1_csn[2]),
        .w_en(sram_w_en),
        .addr(sram_addr_out[12:0]),
        .din(sram_wdata[23:16]),
        .dout(sram_q6)
    );
    Sram_bist bist_7 (
        .CLK(CLK),
        .csn(bank1_csn[3]),
        .w_en(sram_w_en),
        .addr(sram_addr_out[12:0]),
        .din(sram_wdata[31:24]),
        .dout(sram_q7)
    );
   
endmodule
