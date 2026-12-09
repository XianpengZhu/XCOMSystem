module ft245_rx(
    input  wire       clk_100mhz,
    input  wire       rst_n,
    input  wire       rxf_n,
    input  wire [7:0] data_in,
    output reg        oe_n,
    output reg        rd_n,
    output reg [7:0]  fifo_wdata,
    output reg        fifo_wen
);

localparam S_IDLE       = 3'd0;
localparam S_OE_SETUP   = 3'd1;
localparam S_RD_LOW     = 3'd2;
localparam S_LATCH      = 3'd3;
localparam S_RD_HIGH    = 3'd4;
localparam S_OE_RELEASE = 3'd5;

reg [2:0] curr_state;
reg [2:0] cnt;

// Synchronize the asynchronous FTDI RXF# input to clk_100mhz.
(* ASYNC_REG = "TRUE" *) reg rxf_meta;
(* ASYNC_REG = "TRUE" *) reg rxf_sync;

always @(posedge clk_100mhz or negedge rst_n) begin
    if (!rst_n) begin
        rxf_meta <= 1'b1;
        rxf_sync <= 1'b1;
    end else begin
        rxf_meta <= rxf_n;
        rxf_sync <= rxf_meta;
    end
end

always @(posedge clk_100mhz or negedge rst_n) begin
    if (!rst_n) begin
        curr_state <= S_IDLE;
        oe_n       <= 1'b1;
        rd_n       <= 1'b1;
        fifo_wen   <= 1'b0;
        fifo_wdata <= 8'd0;
        cnt        <= 3'd0;
    end else begin
        fifo_wen <= 1'b0;

        case (curr_state)
            S_IDLE: begin
                if (!rxf_sync) begin
                    oe_n       <= 1'b0;
                    curr_state <= S_OE_SETUP;
                    cnt        <= 3'd0;
                end
            end

            S_OE_SETUP: begin
                cnt <= cnt + 3'd1;
                if (cnt >= 3'd1) begin
                    rd_n       <= 1'b0;
                    cnt        <= 3'd0;
                    curr_state <= S_RD_LOW;
                end
            end

            S_RD_LOW: begin
                cnt <= cnt + 3'd1;
                // RD# is held low for 40 ns at 100 MHz.
                // Data is captured in the following S_LATCH state.
                if (cnt >= 3'd2) begin
                    curr_state <= S_LATCH;
                end
            end

            S_LATCH: begin
                fifo_wdata <= data_in;
                fifo_wen   <= 1'b1;
                rd_n       <= 1'b1;
                curr_state <= S_RD_HIGH;
                cnt        <= 3'd0;
            end

            S_RD_HIGH: begin
                cnt <= cnt + 3'd1;
                if (cnt >= 3'd1) begin
                    if (!rxf_sync) begin
                        curr_state <= S_OE_SETUP;
                        cnt        <= 3'd0;
                    end else begin
                        curr_state <= S_OE_RELEASE;
                    end
                end
            end

            S_OE_RELEASE: begin
                oe_n       <= 1'b1;
                curr_state <= S_IDLE;
            end

            default: begin
                curr_state <= S_IDLE;
                oe_n       <= 1'b1;
                rd_n       <= 1'b1;
                cnt        <= 3'd0;
            end
        endcase
    end
end

endmodule
