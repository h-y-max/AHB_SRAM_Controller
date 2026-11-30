module AHB_Slave(
    input  HCLK,
    input  HRESETn,
    input  HSEL,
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
//sram
    input [7:0] sram_q0,
    input [7:0] sram_q1,
    input [7:0] sram_q2,
    input [7:0] sram_q3,
    input [7:0] sram_q4,
    input [7:0] sram_q5,
    input [7:0] sram_q6,
    input [7:0] sram_q7,   
    output [3:0] bank0_csn,
    output [3:0] bank1_csn,
    output sram_w_en,
    output [12:0] sram_addr_out,
    output [31:0] sram_wdata,
//wait&clk
    input wait_req,
    output sram_clk
    );
    //HTRANS type 
    localparam IDLE      = 2'b00;
    localparam BUSY      = 2'b01;
    localparam NONSEQ    = 2'b10;
    localparam SEQ       = 2'b11;

    // HSIZE type 
    localparam bit_8      = 3'b000;
    localparam bit_16     = 3'b001;
    localparam bit_32     = 3'b010;
    
     //HRESP type
    localparam OKAY = 2'b00;
    localparam ERROR = 2'b01;
    localparam RETRY =2'b10;
    localparam SPLIT = 2'b11;

    reg [2:0] HSIZE_r;
    reg HWRITE_r;
    reg [31:0] HADDR_r;
    reg HREADYOUT_r;
    reg dph_vld;
    
always@(posedge HCLK or negedge HRESETn)
        if(!HRESETn) begin
            HSIZE_r  <= 3'd0;
            HWRITE_r <= 1'd0;
            HADDR_r  <= 32'd0;
        end
        else if(HREADY && HSEL && (HTRANS==NONSEQ||HTRANS==SEQ))begin       
            HSIZE_r  <= HSIZE;          
            HWRITE_r <= HWRITE;        
            HADDR_r  <= HADDR;
        end

always@(posedge HCLK or negedge HRESETn)
        if(!HRESETn)
            dph_vld<=1'd0;
        else if(HREADY && HSEL && (HTRANS==NONSEQ||HTRANS==SEQ))
            dph_vld<=1'd1;
        else if(HREADYOUT_r)
            dph_vld<=1'd0;

    wire addr_aligned;
    assign addr_aligned=(HSIZE_r[1:0]==bit_32)?(HADDR_r[1:0]==2'b00):
                        (HSIZE_r[1:0]==bit_16)?(HADDR_r[0]==1'b0):
                         1'b1;
                         
    wire sram_write;
    wire sram_read;
    wire sram_en;
    assign sram_write = dph_vld && addr_aligned && (HWRITE_r);
    assign sram_read = dph_vld && addr_aligned && (!HWRITE_r);
    assign sram_en = (sram_write||sram_read);
    assign sram_w_en = sram_write;
    
    wire [15:0]  sram_addr;
    assign sram_addr = HADDR_r[15:0]; 
    assign sram_addr_out = sram_addr[14:2];
                                               
    reg [3:0] sram_csn;
    wire bank_sel;
    assign bank_sel = sram_en && (sram_addr[15]==0);
    assign bank0_csn = (bank_sel==1)? sram_csn:4'b1111;
    assign bank1_csn = (bank_sel==0)? sram_csn:4'b1111;
always@(*)begin
    sram_csn=4'b1111;
    if(HSIZE_r[1:0]==bit_32)
         sram_csn = 4'b0000;
    else if(HSIZE_r[1:0]==bit_16)begin
         case(HADDR_r[1])
            1'b0:sram_csn = 4'b1100;
            1'b1:sram_csn = 4'b0011;
           default:sram_csn = 4'b1111;
         endcase      
    end
    else if(HSIZE_r[1:0]==bit_8) begin
         case(HADDR_r[1:0])
            2'b00: sram_csn = 4'b1110;
            2'b01: sram_csn = 4'b1101;
            2'b10: sram_csn = 4'b1011;
            2'b11: sram_csn = 4'b0111;
          default:sram_csn=4'b1111;
         endcase
    end
end
//HRESP
    reg [1:0] HRESP_r;
    always@(posedge HCLK or negedge HRESETn)
        if(!HRESETn)
           HRESP_r<=OKAY;
        else if(HREADY && HSEL && (HTRANS==NONSEQ||HTRANS==SEQ))begin
           if(!((HSIZE[1:0]==bit_32)?(HADDR[1:0]==2'b00):(HSIZE[1:0]==bit_16)?(HADDR[0]==1'b0):1'b1))
               HRESP_r<=ERROR;
           else
               HRESP_r<=OKAY;
        end
    assign HRESP=HRESP_r;
         
    assign sram_wdata=HWDATA;
    assign HRDATA=(sram_en==1)?((bank_sel==1)?{sram_q3,sram_q2,sram_q1,sram_q0}:{sram_q7,sram_q6,sram_q5,sram_q4}):32'b0;
//HREADYOUT
    always@(posedge HCLK or negedge HRESETn)
        if(!HRESETn)
            HREADYOUT_r<=1'b1;
        else if(wait_req)
            HREADYOUT_r<=1'b0;
        else
            HREADYOUT_r<=1'b1;
     assign HREADYOUT=HREADYOUT_r;
 //低功耗
 reg sram_clk_en;
always@(posedge HCLK or negedge HRESETn)
   if(!HRESETn)
       sram_clk_en<=1'b0;
   else 
       sram_clk_en<=HSEL && (HTRANS!=IDLE);
 assign sram_clk=HCLK && sram_clk_en;
endmodule
