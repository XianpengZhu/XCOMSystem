module tx_serializer(
    input  wire       clk_62p5mhz,
    input  wire       rst_n,
    input  wire [7:0] fifo_rdata,
    input  wire       fifo_empty,
    output reg        fifo_ren,
    output reg        o_serial
);

`include "pkg_8b10b.vh"

reg [3:0] bit_cnt;
reg [9:0] shift_reg;
reg       rd_reg;

wire [7:0] enc_data;
wire       enc_k;
wire [9:0] enc_code;
wire       enc_rd_next;
wire       enc_err;

// When FIFO is empty, continuously transmit K28.5.
// Otherwise encode the next FIFO data byte.
assign enc_data = fifo_empty ? `K28_5_DATA : fifo_rdata;
assign enc_k    = fifo_empty ? `CTRL_K : `CTRL_D;

enc_8b10b_comb enc_inst (
    .din      (enc_data),
    .kin      (enc_k),
    .rd_in    (rd_reg),
    .code_10b (enc_code),
    .rd_out   (enc_rd_next),
    .err      (enc_err)
);

always @(posedge clk_62p5mhz or negedge rst_n) begin
    if (!rst_n) begin
        bit_cnt  <= 4'd0;
        shift_reg <= 10'd0;
        rd_reg   <= 1'b0;
        fifo_ren <= 1'b0;
        o_serial <= 1'b0;
    end else begin
        fifo_ren <= 1'b0;
        o_serial <= shift_reg[9];

        if (bit_cnt == 4'd9) begin
            shift_reg <= enc_code;
            rd_reg    <= enc_rd_next;
            bit_cnt   <= 4'd0;

            // Request one FIFO read for each transmitted data byte.
            if (!fifo_empty) begin
                fifo_ren <= 1'b1;
            end
        end else begin
            shift_reg <= {shift_reg[8:0], 1'b0};
            bit_cnt   <= bit_cnt + 4'd1;
        end
    end
end

endmodule
