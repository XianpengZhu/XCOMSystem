module main(
    input  wire       rst_btn,
    input  wire       clk_100mhz_raw,

    // FT2232H FT245 asynchronous FIFO interface
    input  wire       rxf_n,
    output wire       oe_n,
    output wire       rd_n,
    input  wire [7:0] ft_data_in,

    // Serial output to UV LED driver
    output wire       o_serial,

    // Status LEDs
    output wire       led_pll_locked,
    output wire       led_fifo_has_data,
    output wire       led_fifo_full
);

wire clk_100mhz;
wire clk_62p5mhz;
wire pll_locked;

wire [7:0] fifo_wdata;
wire       fifo_wen;
wire       fifo_full;

wire [7:0] fifo_rdata;
wire       fifo_ren;
wire       fifo_empty;
wire rst_n = ~rst_btn;

assign led_pll_locked    = pll_locked;
assign led_fifo_full     = fifo_full;
assign led_fifo_has_data = ~fifo_empty;

// Existing Vivado Clock Wizard IP.
// clk_out1 = 62.5 MHz; clk_out2 = 100 MHz.
clk_wiz_0 clk_inst (
    .clk_in1  (clk_100mhz_raw),
    .clk_out1 (clk_62p5mhz),
    .clk_out2 (clk_100mhz),
    .locked   (pll_locked)
);

ft245_rx ft245_rx_inst (
    .clk_100mhz (clk_100mhz),
    .rst_n      (rst_n & pll_locked),
    .rxf_n      (rxf_n),
    .data_in    (ft_data_in),
    .oe_n       (oe_n),
    .rd_n       (rd_n),
    .fifo_wdata (fifo_wdata),
    .fifo_wen   (fifo_wen)
);

// Existing Vivado FIFO Generator IP.
// Configure as 8-bit asynchronous FIFO, with suitable read mode.
// See notes accompanying this file.
fifo_async_8 fifo_inst (
    .wr_clk (clk_100mhz),
    .rd_clk (clk_62p5mhz),
    .din    (fifo_wdata),
    .wr_en  (fifo_wen),
    .rd_en  (fifo_ren),
    .dout   (fifo_rdata),
    .full   (fifo_full),
    .empty  (fifo_empty)
);

tx_serializer tx_serial_inst (
    .clk_62p5mhz (clk_62p5mhz),
    .rst_n       (rst_n & pll_locked),
    .fifo_rdata  (fifo_rdata),
    .fifo_empty  (fifo_empty),
    .fifo_ren    (fifo_ren),
    .o_serial    (o_serial)
);

endmodule
