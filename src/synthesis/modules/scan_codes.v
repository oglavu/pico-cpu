module scan_codes (
    input wire clk,
    input wire rst_n,
    input wire [15:0] code,
    input wire status,
    output reg control,
    output reg [3:0]  num
);

    reg [15:0] code_prev;
    reg [3:0] num_decode;
    reg is_digit;

    wire is_break = (code[15:8] == 8'hF0);

    always @(*) begin
        is_digit   = 1'b1;
        num_decode = 4'd0;

        case (code[7:0])
            8'h45: num_decode = 4'd0; // 0
            8'h16: num_decode = 4'd1; // 1
            8'h1E: num_decode = 4'd2; // 2
            8'h26: num_decode = 4'd3; // 3
            8'h25: num_decode = 4'd4; // 4
            8'h2E: num_decode = 4'd5; // 5
            8'h36: num_decode = 4'd6; // 6
            8'h3D: num_decode = 4'd7; // 7
            8'h3E: num_decode = 4'd8; // 8
            8'h46: num_decode = 4'd9; // 9
            default: begin
                is_digit   = 1'b0;
                num_decode = 4'd0;
            end
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            code_prev <= 16'h0000;
            control   <= 1'b0;
            num       <= 4'd0;
        end else begin
            code_prev <= code;

            if (!status) begin
                control <= 1'b0;
            end else begin
                if ((code != code_prev) && is_break && is_digit) begin
                    num     <= num_decode;
                    control <= 1'b1;
                end
            end
        end
    end

endmodule