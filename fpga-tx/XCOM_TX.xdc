# ============================================================
# XCOM TX / Mimas A7 Mini / XC7A35T-1FTG256C
# Top module: main
# ============================================================

# ---- 0. FPGA configuration ----
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# ---- 1. Board 100 MHz oscillator ----
set_property -dict {PACKAGE_PIN R4 IOSTANDARD LVCMOS33} [get_ports clk_100mhz_raw]
create_clock -period 10.000 -name clk_100mhz_raw [get_ports clk_100mhz_raw]

# ---- 2. FT2232H / FT245 asynchronous FIFO interface ----
# Data bus: FTDI -> FPGA
set_property -dict {PACKAGE_PIN M16 IOSTANDARD LVCMOS33} [get_ports {ft_data_in[0]}]
set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} [get_ports {ft_data_in[1]}]
set_property -dict {PACKAGE_PIN P15 IOSTANDARD LVCMOS33} [get_ports {ft_data_in[2]}]
set_property -dict {PACKAGE_PIN P16 IOSTANDARD LVCMOS33} [get_ports {ft_data_in[3]}]
set_property -dict {PACKAGE_PIN R15 IOSTANDARD LVCMOS33} [get_ports {ft_data_in[4]}]
set_property -dict {PACKAGE_PIN R16 IOSTANDARD LVCMOS33} [get_ports {ft_data_in[5]}]
set_property -dict {PACKAGE_PIN T14 IOSTANDARD LVCMOS33} [get_ports {ft_data_in[6]}]
set_property -dict {PACKAGE_PIN T15 IOSTANDARD LVCMOS33} [get_ports {ft_data_in[7]}]

# FTDI status/control
set_property -dict {PACKAGE_PIN T7 IOSTANDARD LVCMOS33} [get_ports rxf_n]
set_property -dict {PACKAGE_PIN L15 IOSTANDARD LVCMOS33 SLEW FAST} [get_ports oe_n]
set_property -dict {PACKAGE_PIN N12 IOSTANDARD LVCMOS33 SLEW FAST} [get_ports rd_n]

# ---- 3. Serial output ----
set_property -dict {PACKAGE_PIN E12 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 12} [get_ports o_serial]

# ---- 4. Status LEDs ----
# Reuse the first three LED pin assignments from the supplied board document.
set_property -dict {PACKAGE_PIN M15 IOSTANDARD LVCMOS33} [get_ports led_pll_locked]
set_property -dict {PACKAGE_PIN L14 IOSTANDARD LVCMOS33} [get_ports led_fifo_has_data]
set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33} [get_ports led_fifo_full]

# ---- 5. Asynchronous FTDI input timing exceptions ----
# RXF# is synchronized by a two-register synchronizer in ft245_rx.v.
set_false_path -from [get_ports rxf_n]

# FTDI data is sampled in the LATCH state after RD# has been asserted.
# The RTL must retain the documented 40 ns RD# low interval.
set_multicycle_path -setup 4 -from [get_ports {ft_data_in[*]}]
set_multicycle_path -hold 3 -from [get_ports {ft_data_in[*]}]

# ---- 6. Reset input ----
# BTN0 Reset Button
set_property -dict {PACKAGE_PIN F5 IOSTANDARD LVCMOS15} [get_ports rst_btn]
