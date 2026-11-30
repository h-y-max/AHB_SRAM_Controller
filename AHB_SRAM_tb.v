`timescale 1ns/1ps
module AHB_SRAM_tb();
    reg HCLK;
    reg HRESETn;
    reg HSEL;
    reg HWRITE;
    reg wait_req;
    reg [1:0] HTRANS;
    reg [2:0] HSIZE;
    reg [2:0] HBURST;
    reg [31:0] HADDR;
    reg [31:0] HWDATA;
    wire HREADY;
    wire HREADYOUT;
    wire [1:0] HRESP;
    wire [31:0] HRDATA;

    localparam NONSEQ = 2'b10;
    localparam IDLE = 2'b00;
    
    localparam bit_8 = 3'b000;
    localparam bit_16 = 3'b001;
    localparam bit_32 = 3'b010;
    
    localparam OKAY = 2'b00;
    localparam ERROR = 2'b01;

 // 参考模型：bank(addr[15]) + 字地址(addr[14:2])，共 16384 字
    reg [31:0] model_mem [0:16383];
    
//单从机：总线 HREADY 接回从机自己的 HREADYOUT
    assign HREADY = HREADYOUT;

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
        .HRDATA(HRDATA),
        .wait_req(wait_req)
    );

    initial HCLK = 0;
    always #10 HCLK = ~HCLK;

    // 工具函数 
    function [31:0] lane_mask(input [2:0] size, input [31:0] addr);
        case(size)
            bit_32:lane_mask = 32'hFFFF_FFFF;
            bit_16:lane_mask = (addr[1])?32'hFFFF_0000:32'h0000_FFFF;
            default:lane_mask = (32'h0000_00FF<<(addr[1:0]*8));
        endcase
    endfunction

    function [4:0] lane_shift(input [2:0] size, input [31:0] addr);
        case(size)
            bit_32:lane_shift = 0;
            bit_16:lane_shift =(addr[1])?16:0;
           default:lane_shift = addr[1:0] * 8;
        endcase
    endfunction

    //  写事务（exp_err=1 时期望 HRESP=ERROR，模型不记账） 
    task ahb_write(input [31:0] addr, input [2:0] size, input [31:0] data, input exp_err);
        reg [31:0] m;
        reg [31:0] msk;
        begin
            @(posedge HCLK);
            HSEL<=1; 
            HTRANS<=NONSEQ; 
            HWRITE<=1; 
            HADDR<=addr; 
            HSIZE<=size; 
            HBURST<=3'b000;
            @(posedge HCLK);
            HSEL<=0; 
            HTRANS<=IDLE; 
            HWDATA<=(data<<lane_shift(size, addr));   // 数据放到与地址对应的字节道
            begin:wr_wait
                forever begin
                    @(posedge HCLK); 
                    #1;
                    if (HREADYOUT===1'b1) disable wr_wait;
                end
            end
            if(exp_err)begin
                if(HRESP!==ERROR) begin
                    $display("FAIL: write %h expect ERROR, got HRESP=%b",addr , HRESP); $finish;
                end
            end
            else begin
                if(HRESP!==OKAY) begin
                    $display("FAIL: write %h expect OKAY, got HRESP=%b", addr , HRESP); $finish;
                end
                msk=lane_mask(size, addr);
                m=model_mem[addr[15:2]];
                model_mem[addr[15:2]]=(m & ~msk) | ((data << lane_shift(size,addr)) & msk);
            end
        end
    endtask

    //  读事务（自校验；每读插一个等待，wait_req 从地址相拉起） 
    task ahb_read(input [31:0] addr, input [2:0] size, input exp_err, output [31:0] data);
        reg [31:0] msk, exp;
        begin
            @(posedge HCLK);
            HSEL<=1; 
            HTRANS<=NONSEQ; 
            HWRITE<=0; 
            HADDR<=addr; 
            HSIZE<=size; 
            HBURST<=3'b000;
            wait_req <= 1'b1;                 // 地址相就拉等待
            @(posedge HCLK);
            HSEL<=0; 
            HTRANS<=IDLE;
            wait_req <= 1'b0;                 // 数据相第一拍后释放
            @(posedge HCLK); 
            #1;                              // 数据相被拉长一拍，q 已落地且门还开着
            while(HREADYOUT !== 1'b1)begin
                @(posedge HCLK); 
                #1;                         // 防御：若 DUT 还有额外等待就继续等
            end
            data=HRDATA;
            if(exp_err)begin
                if(HRESP !== ERROR)begin
                    $display("FAIL: read %h expect ERROR, got HRESP=%b", addr, HRESP); 
                    $finish;
                end
            end
            else begin
                if(HRESP!==OKAY) begin
                    $display("FAIL: read %h expect OKAY, got HRESP=%b", addr, HRESP); 
                    $finish;
                end
                msk=lane_mask(size, addr);
                exp=model_mem[addr[15:2]] & msk;
                if((HRDATA & msk) !== exp)begin
                    $display("FAIL: read %h(size %0d) got %h, exp %h", addr, size, HRDATA & msk, exp);
                    $finish;
                end
            end
        end
    endtask

    // ---------- 剧本 ----------
    integer i;
    reg [31:0] rdata;
    reg [31:0] addr;
    reg [31:0] wdata;
    reg [2:0] size;

    initial begin
        HSEL=0; 
        HTRANS=IDLE; 
        HWRITE=0; 
        HADDR=0; 
        HWDATA=0;
        HSIZE=bit_32; 
        HBURST=3'b000; 
        wait_req=0;
        HRESETn=0;
        repeat(5)@(posedge HCLK);
        HRESETn<=1;
        repeat(5)@(posedge HCLK);

        // 测试点1：复位初态
        if(HREADYOUT!==1'b1)begin 
               $display("FAIL: HREADYOUT should be 1 after reset"); 
               $finish; 
        end
        if(HRDATA!==32'h0000_0000)begin 
               $display("FAIL: HRDATA should be 0 after reset"); 
               $finish; 
        end
        $display("TP1 PASSED: reset state OK");

        // 测试点2：32 位单发写读，覆盖两个 bank
        ahb_write(32'h0000_0000,bit_32,32'h1111_2222,0);
        ahb_write(32'h0000_0004,bit_32,32'h3333_4444,0);
        ahb_write(32'h0000_1230,bit_32,32'hA5A5_5A5A,0);
        ahb_write(32'h0000_8000,bit_32,32'hDEAD_BEEF,0);
        ahb_write(32'h0000_FFFC,bit_32,32'h0BAD_C0DE,0);
        ahb_read (32'h0000_0000,bit_32,0,rdata);
        ahb_read (32'h0000_0004,bit_32,0,rdata);
        ahb_read (32'h0000_1230,bit_32,0,rdata);
        ahb_read (32'h0000_8000,bit_32,0,rdata);
        ahb_read (32'h0000_FFFC,bit_32,0,rdata);
        $display("TP2 PASSED: 32-bit write/read both banks OK");

        // 测试点3：字节/半字写，整字读回（字节使能路径）
        ahb_write(32'h0000_0020,bit_8,32'h0000_00AA,0);
        ahb_write(32'h0000_0021,bit_8,32'h0000_00BB,0);
        ahb_write(32'h0000_0022,bit_8,32'h0000_00CC,0);
        ahb_write(32'h0000_0023,bit_8,32'h0000_00DD,0);
        ahb_read (32'h0000_0020,bit_32,0,rdata);   // 期望 DDCC_BBAA
        ahb_write(32'h0000_0028,bit_16,32'h0000_1122,0);
        ahb_write(32'h0000_002A,bit_16,32'h0000_3344,0);
        ahb_read (32'h0000_0028,bit_32,0,rdata);   // 期望 3344_1122
        ahb_write(32'h0000_8003,bit_8,32'h0000_0077,0);
        ahb_read (32'h0000_8000,bit_32,0,rdata);   // bank1 字节使能
        ahb_read (32'h0000_8003,bit_8,0,rdata);
        ahb_read (32'h0000_002A,bit_16,0,rdata);   // 半字读：只比高 16 位
        $display("TP3 PASSED: byte/halfword lane enables OK");

        // 测试点4：非对齐访问 → 当笔 ERROR，且无副作用
        ahb_write(32'h0000_0100,bit_32,32'h5555_6666,0);
        ahb_write(32'h0000_0104,bit_32,32'hAAAA_BBBB,0);  // 先给 0x104 一个已知值
        ahb_write(32'h0000_0102,bit_32,32'h7777_8888,1);  // 非对齐 32 位 → 当笔 ERROR
        ahb_write(32'h0000_0105,bit_16,32'h0000_9999,1);  // 非对齐 16 位 → 当笔 ERROR
        ahb_read (32'h0000_0100,bit_32,0,rdata);          // 必须还是 5555_6666
        ahb_read (32'h0000_0104,bit_32,0,rdata);          // 必须还是 AAAA_BBBB ←真检查
        $display("TP4 PASSED: misaligned access returns ERROR, no side effect");

        // 测试点5：wait_req 在数据相期间插入（地址已被采样后再拉）
        fork
            begin:wr_proc
                ahb_write(32'h0000_0200,bit_32,32'hCAFE_F00D,0);
            end
            begin:wr_rel
                repeat(2)@(posedge HCLK);        // 等地址相过去（写 task 的前两个沿）
                wait_req <= 1'b1;                // 此刻才拉：地址已安全采样
                repeat(3)@(posedge HCLK); 
                #1;
                if(HREADYOUT !== 1'b0)begin
                    $display("FAIL: HREADYOUT should be 0 under wait_req"); 
                    $finish;
                end
                wait_req <= 1'b0;
            end
        join
        ahb_read(32'h0000_0200,bit_32,0,rdata);
        $display("TP5 PASSED: wait_req backpressure OK");

        // 测试点6：随机压力（窗口 0x0400~0x07FF 先初始化，再随机读写）
        for(i=0;i<256;i=i+1)
            ahb_write(32'h0000_0400+(i<<2),bit_32,{$random},0);
        for(i=0;i<200;i=i+1) begin
            size={$random}%3;                       // 0=8bit 1=16bit 2=32bit
            addr=32'h0000_0400+(({$random}%256)<<2);
            if(size == bit_16) 
                   addr[0] = 1'b0;
            if(size == bit_32)
                   addr[1:0] = 2'b00;
            if(({$random} & 1) == 0)
                ahb_write(addr,size,{$random},0);
            else
                ahb_read(addr,size,0,rdata);
        end
        $display("TP6 PASSED: random stress 200 ops OK");

        $display("ALL TEST POINTS PASSED");
        $finish;
    end

    // 看门狗
    initial begin
        #200_000;
        $display("FAIL: TIMEOUT!");
        $finish;
    end

endmodule
