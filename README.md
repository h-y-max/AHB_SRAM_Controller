# AHB_SRAM — AHB 从机接口的 SRAM 控制器

AHB-Lite 从机接口的 64 KB SRAM 控制器：AHB 协议层完成地址相采样、字节选通、对齐检查与等待状态控制；存储层为两个 32 KB bank（各含 4 个 8 bit 字节片），支持 8 / 16 / 32 bit 访问，非对齐访问返回 ERROR 且不产生副作用。

语言：Verilog-2001（使用 $clog2，需工具支持）

## 特性

- 标准 AHB 从机时序：地址相采样 HSIZE / HWRITE / HADDR，数据相执行；HREADYOUT 支持等待状态
- 8 / 16 / 32 bit 访问，按 HSIZE 与地址低位生成字节片选通
- 非对齐访问检测：32 bit 要求字对齐、16 bit 要求半字对齐，违例返回 HRESP = ERROR，且写使能被对齐信号门控（无副作用）
- 64 KB 存储：两个 32 KB bank（HADDR[15] 划分），每 bank 4 片 8 KB × 8 bit
- SRAM 时钟门控：仅当选中且总线非空闲时给 SRAM 供时钟，空闲期不翻转
- wait_req 反压：可强制 HREADYOUT 插入任意拍等待

## 存储映射

- bank0：0x0000_0000 - 0x0000_7FFF（HADDR[15] = 0）
- bank1：0x0000_8000 - 0x0000_FFFF（HADDR[15] = 1）
- 片内字地址：sram_addr = HADDR[14:2]，每 bank 8K × 32 bit，字节片内由 sram_csn 选通

## 顶层接口

- HCLK / HRESETn：时钟、复位（低有效）
- HSEL / HTRANS / HSIZE / HBURST / HWRITE / HADDR / HWDATA / HREADY：AHB 从机输入
- HREADYOUT / HRESP / HRDATA：AHB 从机输出
- wait_req：外部强制等待输入（拉低 HREADYOUT）

## 设计说明

### 1. 系统结构

四层结构：AHB_SRAM（顶层）→ AHB_Slave（协议层）→ Sram_core（bank 阵列）→ Sram_bist（行为级 SRAM 模型，8192 × 8 bit）。协议层与存储层之间是干净的 SRAM 接口（地址、数据、片选、写使能、门控时钟），便于替换为真实 SRAM 宏单元。

### 2. AHB 协议层

地址相：HREADY && HSEL &&（NONSEQ || SEQ）时锁存 HSIZE / HWRITE / HADDR，同时置 dph_vld 标记数据相有效；数据相结束后清 dph_vld。HBURST 未译码，突发依赖主机逐拍给出地址——每拍都重新采样，INCR 类突发可透明工作。

### 3. 字节选通与对齐检查

片选译码：32 bit → 4 片全选；16 bit → 按 HADDR[1] 选高低半字；8 bit → 按 HADDR[1:0] 四选一（低有效）。对齐检查在地址相进行：违例置 HRESP = ERROR，且 sram_write 被对齐信号门控，非对齐写不会污染存储器。

### 4. SRAM 与低功耗

Sram_bist 为同步读写模型：读数据在时钟沿后一拍才出现在 dout，片选无效时输出 X；HRDATA 由片选与 bank 选择信号组合拼接输出。SRAM 时钟门控产生：sram_clk = HCLK &&（HSEL && HTRANS ≠ IDLE），总线空闲期 SRAM 时钟不翻转。同步读的一拍延迟决定了读事务需要等待状态（见下节）。

### 5. 等待状态

HREADYOUT 默认拉高，wait_req 有效期间拉低。由于 SRAM 同步读，数据在读使能后一拍才有效，读事务必须插入一拍等待才能保证 HRDATA 在拉长后的数据相内被主机采到——testbench 在每次读时通过 wait_req 插入等待。

## 验证

Testbench 内置 16384 字参考模型（model_mem）；单从机系统 HREADY 回接 HREADYOUT。字节道语义由 lane_mask / lane_shift 函数建模（写屏蔽、读比对、写数据移位对齐），任一处不符立即 FAIL。看门狗 200 μs。

- TP1：复位初态 —— HREADYOUT = 1，HRDATA = 0
- TP2：32 位单发写读，覆盖两个 bank（含 bank1 首字 0x8000 与末字 0xFFFC）
- TP3：字节 / 半字写 + 整字读回（字节使能路径），bank1 字节使能，半字读只比对高 16 位
- TP4：非对齐 32 / 16 位访问返回 ERROR，且写无副作用（邻居地址读回校验）
- TP5：wait_req 在数据相期间插入（fork / join 并发释放），检验反压
- TP6：0x0400 - 0x07FF 窗口初始化后 200 次随机读写混合（随机 size / 地址 / 方向）

仿真波形：

![AHB_SRAM 仿真波形](AHB_sram.png)

## 可改进点

- 同步读 SRAM 的一拍延迟目前依赖外部 wait_req 插入等待，未在 Slave 内做成自动（HREADYOUT 与 SRAM 读延迟联动）；若主机不插等待会产生协议时序违例
- HRESP = ERROR 为单周期响应，未按 AHB 规范做双周期 ERROR
- HBURST 未译码，WRAP 类突发未做边界处理
- Sram_bist 名为 BIST 但无内建自测试逻辑，仅为行为级 SRAM 模型，命名易误导
- testbench 未覆盖：SEQ 突发、BUSY 传输、背靠背（pipeline）传输
