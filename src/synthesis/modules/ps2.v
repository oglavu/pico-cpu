module ps2 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       ps2_clk,
    input  wire       ps2_data,
    output reg [15:0] code
);

    // Synchronizers
    reg [2:0] ps2_clk_sync;
    reg [1:0] ps2_data_sync;

    // Receiver state
    reg [3:0]  bit_cnt;
    reg [10:0] shift_reg;

    wire ps2_clk_fall;
    wire data_bit;

    reg [10:0] frame;
    reg        frame_valid;

    assign ps2_clk_fall = (ps2_clk_sync[2:1] == 2'b10);
    assign data_bit     = ps2_data_sync[1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ps2_clk_sync  <= 3'b111;
            ps2_data_sync <= 2'b11;
        end else begin
            ps2_clk_sync  <= {ps2_clk_sync[1:0], ps2_clk};
            ps2_data_sync <= {ps2_data_sync[0], ps2_data};
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bit_cnt    <= 4'd0;
            shift_reg  <= 11'd0;
            frame      <= 11'd0;
            frame_valid <= 1'b0;
            code       <= 16'd0;
        end else begin
            frame_valid <= 1'b0;

            if (ps2_clk_fall) begin
                shift_reg[bit_cnt] <= data_bit;

                if (bit_cnt == 4'd10) begin
                    frame[9:0]  <= shift_reg[9:0];
                    frame[10]   <= data_bit;
                    bit_cnt     <= 4'd0;

                    if ((shift_reg[0] == 1'b0) &&                       // start
                        (data_bit == 1'b1) &&                           // stop
                        (^ {shift_reg[9:1]} == 1'b1)) begin             // odd parity
                        code <= {code[7:0], shift_reg[8:1]};
                        frame_valid <= 1'b1;
                    end
                end else begin
                    bit_cnt <= bit_cnt + 4'd1;
                end
            end
        end
    end

endmodule