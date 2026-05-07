module color_codes (
    input [5:0] num,
    output [23:0] code
);

wire [3:0] ones, tens;

bcd bcd_inst (
    .in(num),
    .ones(ones),
    .tens(tens)
);

assign code = {digit_to_color(tens), digit_to_color(ones)};

function [11:0] digit_to_color;
    input [3:0] digit;
    begin
        case (digit)
            4'd0: digit_to_color = 12'h000; // crna
            4'd1: digit_to_color = 12'hF00; // crvena
            4'd2: digit_to_color = 12'hF80; // narandzasta
            4'd3: digit_to_color = 12'hFF0; // zuta
            4'd4: digit_to_color = 12'h0F0; // zelena
            4'd5: digit_to_color = 12'h0FF; // cijan
            4'd6: digit_to_color = 12'h08F; // svetloplava
            4'd7: digit_to_color = 12'h00F; // plava
            4'd8: digit_to_color = 12'hF0F; // magenta
            4'd9: digit_to_color = 12'hFFF; // bela
            default: digit_to_color = 12'h000;
        endcase
    end
endfunction
    
endmodule