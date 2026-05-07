module ssd(
    input [3:0] in,
    output reg [6:0] out
);
    // gfedcba
    //     aaa
    //    f   b
    //     ggg
    //    e   c
    //     ddd

    always @(*) begin
        case(in)
            4'h0: out = 7'b1000000;  // _fedcba
            4'h1: out = 7'b1111001;  // ____cb_
            4'h2: out = 7'b0100100;  // g_ed_ba
            4'h3: out = 7'b0110000;  // g__dcba
            4'h4: out = 7'b0011001;  // gf__cb_
            4'h5: out = 7'b0010010;  // gf_dc_a
            4'h6: out = 7'b0000010;  // gfedc_a
            4'h7: out = 7'b1111000;  // ____cba
            4'h8: out = 7'b0000000;  // gfedcba
            4'h9: out = 7'b0010000;  // gf_dcba
            4'hA: out = 7'b0001000;  // gfe_cba
            4'hB: out = 7'b0000011;  // gfedc__
            4'hC: out = 7'b1000110;  // _fed__a
            4'hD: out = 7'b0100001;  // g_edcb_
            4'hE: out = 7'b0000110;  // gfed__a
            4'hF: out = 7'b0001110;  // gfe___a
            default: out = 7'b1111111;  // all off
        endcase
    end

endmodule
