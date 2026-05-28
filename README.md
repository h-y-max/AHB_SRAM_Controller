# AHB_SRAM_Controller

## 设计功能

**AHB Slave 模块**
- 支持 AHB-Lite 协议，响应 NONSEQ 和 SEQ 传输
- 锁存地址和控制信号，匹配 AHB 流水线与 SRAM 时序
- 输出 HREADYOUT 和 HRESP 响应信号

**SRAM 核心模块**
- 8 个 8KB SRAM 拼接成 64KB 存储空间
- 地址映射：HADDR[15] 选 Bank，HADDR[14:2] 作字地址
- 支持 32 位、16 位、8 位读写操作
- 低功耗片选控制（未选中 Bank 自动关闭）

**顶层模块**
- 例化 AHB Slave 和 SRAM Core
- 连接 AHB 总线信号

## 验证方法

- 仿真环境：Vivado 自带仿真器
- 测试流程：写地址 0xffff8000~0xffff802c 数据 0x80000001~0x8000000c → 读回对比
- 分别测试 32 位、16 位、8 位读操作

## 仿真结果

![AHB-SRAM 波形图](AHB_sram.png)

上图展示了：
- 写操作（HWRITE=1）：地址递增，数据 80000001~8000000c
- 读操作（HWRITE=0）：读回数据与写入数据一致
- HREADYOUT 始终保持高电平（无等待）

## 文件说明

- AHB_SRAM.v：顶层连接模块
- AHB_Slave.v：AHB 从机模块
- Sram_core.v：SRAM 核心模块
- sram_bist.v：单个 SRAM 模型
- AHB_SRAM_tb.v：仿真 testbench

## 许可证

MIT License
