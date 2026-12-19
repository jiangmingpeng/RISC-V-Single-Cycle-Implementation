## 本文件是 Basys3 rev B 开发板的通用 .xdc 约束文件
## 在工程中使用时：
## - 取消注释所用引脚对应的行
## - 把每行 get_ports 后面的端口名改成顶层信号名

## 时钟信号
set_property -dict {PACKAGE_PIN W5 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -period 12.000 -name sys_clk_pin -waveform {0.000 6.000} -add [get_ports clk]


##按键
set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports rst]



## 配置选项，适用于所有设计
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]

## SPI 配置模式选项，用于 QSPI 启动，适用于所有设计
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 33 [current_design]
set_property CONFIG_MODE SPIx4 [current_design]
