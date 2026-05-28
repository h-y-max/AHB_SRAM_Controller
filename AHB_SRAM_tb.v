`timescale 1ns/1ps
`define WCLK_PERIOD 20
module AHB_SRAM_tb();
       reg HCLK;
       reg HRESETn;
       reg HSEL;
       reg [1:0] HTRANS;
       reg [2:0] HBURST;
       reg [2:0] HSIZE;
       reg HWRITE;
       reg [31:0] HADDR;
       reg [31:0] HWDATA;
       reg HREADY;
       wire HREADYOUT;
       wire [1:0] HRESP;
       wire [31:0] HRDATA;
       
AHB_SRAM AHB_SRAM_inst(
    .HCLK(HCLK),
    .HRESETn(HRESETn),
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
    .HRDATA(HRDATA)
);

initial HCLK=0;
always  #(`WCLK_PERIOD/2)  HCLK = ~HCLK;

initial begin
    HRESETn = 1'b0; 
    HSEL = 1'b0;
    HREADY = 1'b0;
    HTRANS= 2'b0;
    repeat(5)@(posedge HCLK); 
    HRESETn = 1'b1; 
    HSEL = 1'b1; 
    HBURST = 3'b000;
    HREADY = 1'b1;
    HTRANS = 2'b10;
end

initial begin
    @(posedge HRESETn);
    repeat(5)@(posedge HCLK); 
//Ð´    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8000; 
    @(posedge HCLK);
    HWDATA=32'h8000_0001;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8004;
    @(posedge HCLK);
    HWDATA=32'h8000_0002;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8008;
    @(posedge HCLK);
    HWDATA=32'h8000_0003;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_800c;
    @(posedge HCLK);
    HWDATA=32'h8000_0004;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8010;
    @(posedge HCLK);
    HWDATA=32'h8000_0005;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8014;
    @(posedge HCLK);
    HWDATA=32'h8000_0006;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8018;
    @(posedge HCLK);
    HWDATA=32'h8000_0007;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_801c;
    @(posedge HCLK);
    HWDATA=32'h8000_0008;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8020;
    @(posedge HCLK);
    HWDATA=32'h8000_0009;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8024;
    @(posedge HCLK);
    HWDATA=32'h8000_000a;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_8028;
    @(posedge HCLK);
    HWDATA=32'h8000_000b;
    @(posedge HCLK);
    
    HWRITE = 1; HSIZE = 3'b010; HADDR = 32'hffff_802c;
    @(posedge HCLK);
    HWDATA=32'h8000_000c;
    @(posedge HCLK);
    
    repeat(5) @(posedge HCLK);
//¶Á
    HWRITE = 0; HSIZE = 3'b000; HADDR = 32'hffff_8000;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b001; HADDR = 32'hffff_8004;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b010; HADDR = 32'hffff_8008;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b000; HADDR = 32'hffff_800c;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b001; HADDR = 32'hffff_8010;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b010; HADDR = 32'hffff_8014;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b000; HADDR = 32'hffff_801c;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b001; HADDR = 32'hffff_8020;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b010; HADDR = 32'hffff_8024;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b000; HADDR = 32'hffff_8028;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    
    HWRITE = 0; HSIZE = 3'b001; HADDR = 32'hffff_802c;
    @(posedge HCLK);
    repeat(2)@(posedge HCLK);
    $finish;
end
endmodule