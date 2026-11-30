module AHB_SRAM(
    input HCLK,
    input HRESETn,
    input HSEL,
    input [1:0] HTRANS,
    input [2:0] HSIZE,
    input [2:0] HBURST,
    input HWRITE,
    input [31:0] HADDR,
    input [31:0] HWDATA,
    input HREADY,
    output HREADYOUT,
    output [1:0] HRESP,
    output [31:0] HRDATA,
    input wait_req 
    );

    wire sram_clk;
    wire [7:0] sram_q0;
    wire [7:0] sram_q1;
    wire [7:0] sram_q2;
    wire [7:0] sram_q3;
    wire [7:0] sram_q4;
    wire [7:0] sram_q5;
    wire [7:0] sram_q6;
    wire [7:0] sram_q7;   
    wire [3:0] bank0_csn;
    wire [3:0] bank1_csn;
    wire sram_w_en;
    wire [12:0] sram_addr_out;
    wire [31:0] sram_wdata;   

AHB_Slave AHB_Slave_inst( 
        .HCLK(HCLK),
        .HRESETn (HRESETn),
        .HSEL(HSEL),
        .HTRANS(HTRANS),
        .HSIZE(HSIZE),
        .HBURST(HBURST),
        .HWRITE(HWRITE),
        .HADDR(HADDR),
        .HWDATA(HWDATA),
        .HREADY(HREADY),
        .HREADYOUT(HREADYOUT),
        .HRESP(HRESP),
        .HRDATA(HRDATA),
        .sram_q0(sram_q0),
        .sram_q1(sram_q1),
        .sram_q2(sram_q2),
        .sram_q3(sram_q3),
        .sram_q4(sram_q4),                                      
        .sram_q5(sram_q5),
        .sram_q6(sram_q6),
        .sram_q7(sram_q7),
        .bank0_csn(bank0_csn),
        .bank1_csn(bank1_csn),
        .sram_w_en(sram_w_en),
        .sram_addr_out(sram_addr_out),
        .sram_wdata(sram_wdata),
        .wait_req(wait_req),
        .sram_clk(sram_clk)
    );
Sram_core Sram_core_inst(
        .CLK(sram_clk),
        .bank0_csn(bank0_csn),
        .bank1_csn(bank1_csn),
        .sram_w_en(sram_w_en),
        .sram_addr_out(sram_addr_out),
        .sram_wdata(sram_wdata),
        .sram_q0(sram_q0),
        .sram_q1(sram_q1),
        .sram_q2(sram_q2),
        .sram_q3(sram_q3),
        .sram_q4(sram_q4),
        .sram_q5(sram_q5),
        .sram_q6(sram_q6),
        .sram_q7(sram_q7)
    );
endmodule
