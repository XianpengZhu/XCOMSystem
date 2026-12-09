`timescale 1ns / 1ps

module enc_8b10b_comb (
    input  wire [7:0] din,
    input  wire       kin,
    input  wire       rd_in,
    output reg  [9:0] code_10b,
    output reg        rd_out,
    output reg        err
);

wire [4:0] din_5b = din[4:0];
wire [2:0] din_3b = din[7:5];

reg [5:0] sym6_rd_neg;
reg [5:0] sym6_rd_pos;
reg [5:0] sym6_sel;
reg [3:0] sym4_rd_neg;
reg [3:0] sym4_rd_pos;
reg [3:0] sym4_sel;

always @(*) begin
    case (din_5b)
        5'd00: begin sym6_rd_neg=6'b100111; sym6_rd_pos=6'b011000; end
        5'd01: begin sym6_rd_neg=6'b011101; sym6_rd_pos=6'b100010; end
        5'd02: begin sym6_rd_neg=6'b101101; sym6_rd_pos=6'b010010; end
        5'd03: begin sym6_rd_neg=6'b110001; sym6_rd_pos=6'b110001; end
        5'd04: begin sym6_rd_neg=6'b110101; sym6_rd_pos=6'b001010; end
        5'd05: begin sym6_rd_neg=6'b101001; sym6_rd_pos=6'b101001; end
        5'd06: begin sym6_rd_neg=6'b011001; sym6_rd_pos=6'b011001; end
        5'd07: begin sym6_rd_neg=6'b111000; sym6_rd_pos=6'b000111; end
        5'd08: begin sym6_rd_neg=6'b111001; sym6_rd_pos=6'b000110; end
        5'd09: begin sym6_rd_neg=6'b100101; sym6_rd_pos=6'b100101; end
        5'd10: begin sym6_rd_neg=6'b101100; sym6_rd_pos=6'b101100; end
        5'd11: begin sym6_rd_neg=6'b110100; sym6_rd_pos=6'b110100; end
        5'd12: begin sym6_rd_neg=6'b011011; sym6_rd_pos=6'b100100; end
        5'd13: begin sym6_rd_neg=6'b010111; sym6_rd_pos=6'b101000; end
        5'd14: begin sym6_rd_neg=6'b011110; sym6_rd_pos=6'b100001; end
        5'd15: begin sym6_rd_neg=6'b101110; sym6_rd_pos=6'b010001; end
        5'd16: begin sym6_rd_neg=6'b011011; sym6_rd_pos=6'b100100; end
        5'd17: begin sym6_rd_neg=6'b100011; sym6_rd_pos=6'b100011; end
        5'd18: begin sym6_rd_neg=6'b010011; sym6_rd_pos=6'b010011; end
        5'd19: begin sym6_rd_neg=6'b110010; sym6_rd_pos=6'b110010; end
        5'd20: begin sym6_rd_neg=6'b001011; sym6_rd_pos=6'b001011; end
        5'd21: begin sym6_rd_neg=6'b101010; sym6_rd_pos=6'b101010; end
        5'd22: begin sym6_rd_neg=6'b011010; sym6_rd_pos=6'b011010; end
        5'd23: begin sym6_rd_neg=6'b111010; sym6_rd_pos=6'b000101; end
        5'd24: begin sym6_rd_neg=6'b110011; sym6_rd_pos=6'b001100; end
        5'd25: begin sym6_rd_neg=6'b100110; sym6_rd_pos=6'b100110; end
        5'd26: begin sym6_rd_neg=6'b010110; sym6_rd_pos=6'b010110; end
        5'd27: begin sym6_rd_neg=6'b110110; sym6_rd_pos=6'b001001; end
        5'd28: begin sym6_rd_neg=6'b001110; sym6_rd_pos=6'b001110; end
        5'd29: begin sym6_rd_neg=6'b101111; sym6_rd_pos=6'b010000; end
        5'd30: begin sym6_rd_neg=6'b011100; sym6_rd_pos=6'b011100; end
        5'd31: begin sym6_rd_neg=6'b010101; sym6_rd_pos=6'b010101; end
        default: begin sym6_rd_neg=6'b000000; sym6_rd_pos=6'b000000; end
    endcase
end

always @(*) begin
    case (din_3b)
        3'd0: begin sym4_rd_neg=4'b0100; sym4_rd_pos=4'b1011; end
        3'd1: begin sym4_rd_neg=4'b1001; sym4_rd_pos=4'b0110; end
        3'd2: begin sym4_rd_neg=4'b0101; sym4_rd_pos=4'b1010; end
        3'd3: begin sym4_rd_neg=4'b1100; sym4_rd_pos=4'b0011; end
        3'd4: begin sym4_rd_neg=4'b1101; sym4_rd_pos=4'b0010; end
        3'd5: begin sym4_rd_neg=4'b1010; sym4_rd_pos=4'b0101; end
        3'd6: begin sym4_rd_neg=4'b0110; sym4_rd_pos=4'b1001; end
        3'd7: begin sym4_rd_neg=4'b1110; sym4_rd_pos=4'b0001; end
        default: begin sym4_rd_neg=4'b0000; sym4_rd_pos=4'b0000; end
    endcase
end

// Signed disparity values are required: a 6-bit symbol can have
// disparity -3 through +3, and a 4-bit symbol -2 through +2.
function integer disp6;
    input [5:0] s;
    integer cnt;
    integer i;
    begin
        cnt = 0;
        for (i = 0; i < 6; i = i + 1)
            cnt = cnt + s[i];
        disp6 = cnt - 3;
    end
endfunction

function integer disp4;
    input [3:0] s;
    integer cnt;
    integer i;
    begin
        cnt = 0;
        for (i = 0; i < 4; i = i + 1)
            cnt = cnt + s[i];
        disp4 = cnt - 2;
    end
endfunction

integer d6;
integer d4;
integer total_disp;
reg [5:0] sym6_k;
reg [3:0] sym4_k;
reg       k_valid;

always @(*) begin
    k_valid = 1'b0;
    sym6_k  = 6'd0;
    sym4_k  = 4'd0;

    if (kin) begin
        case ({din_3b, din_5b})
            {3'd0,5'd28}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110000 : 6'b001111; sym4_k=rd_in ? 4'b1011 : 4'b0100; end
            {3'd1,5'd28}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110000 : 6'b001111; sym4_k=rd_in ? 4'b0110 : 4'b1001; end
            {3'd2,5'd28}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110000 : 6'b001111; sym4_k=rd_in ? 4'b1010 : 4'b0101; end
            {3'd3,5'd28}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110000 : 6'b001111; sym4_k=rd_in ? 4'b0011 : 4'b1100; end
            {3'd4,5'd28}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110000 : 6'b001111; sym4_k=rd_in ? 4'b0010 : 4'b1101; end
            {3'd5,5'd28}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110000 : 6'b001111; sym4_k=rd_in ? 4'b0101 : 4'b1010; end
            {3'd6,5'd28}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110000 : 6'b001111; sym4_k=rd_in ? 4'b1001 : 4'b0110; end
            {3'd7,5'd28}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110000 : 6'b001111; sym4_k=rd_in ? 4'b0001 : 4'b1110; end
            {3'd7,5'd23}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b100001 : 6'b011110; sym4_k=4'b1110; end
            {3'd7,5'd27}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b100101 : 6'b011010; sym4_k=4'b1110; end
            {3'd7,5'd29}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b101001 : 6'b010110; sym4_k=4'b1110; end
            {3'd7,5'd30}: begin k_valid=1'b1; sym6_k=rd_in ? 6'b110001 : 6'b000011; sym4_k=4'b1110; end
            default: k_valid=1'b0;
        endcase
    end
end

always @(*) begin
    err        = 1'b0;
    sym6_sel   = 6'd0;
    sym4_sel   = 4'd0;
    code_10b   = 10'd0;
    rd_out     = rd_in;
    d6         = 0;
    d4         = 0;
    total_disp = 0;

    if (kin) begin
        if (!k_valid) begin
            err      = 1'b1;
            code_10b = 10'd0;
            rd_out   = rd_in;
        end else begin
            sym6_sel = sym6_k;
            sym4_sel = sym4_k;
            d6 = disp6(sym6_sel);
            d4 = disp4(sym4_sel);
            total_disp = d6 + d4;
            code_10b = {sym6_sel, sym4_sel};

            if (total_disp > 0)
                rd_out = 1'b1;
            else if (total_disp < 0)
                rd_out = 1'b0;
            else
                rd_out = rd_in;
        end
    end else begin
        if (rd_in == 1'b0)
            sym6_sel = sym6_rd_neg;
        else
            sym6_sel = sym6_rd_pos;

        d6 = disp6(sym6_sel);

        if ((rd_in == 1'b0 && d6 == 2) ||
            (rd_in == 1'b1 && d6 == 0))
            sym4_sel = sym4_rd_pos;
        else
            sym4_sel = sym4_rd_neg;

        d4 = disp4(sym4_sel);
        total_disp = d6 + d4;
        code_10b = {sym6_sel, sym4_sel};

        if (total_disp > 0)
            rd_out = 1'b1;
        else if (total_disp < 0)
            rd_out = 1'b0;
        else
            rd_out = rd_in;
    end
end

endmodule
