module vga (
    input wire clk,
    input wire rst_n,
    input wire [23:0] code,
    output reg hsync,
    output reg vsync,
    output reg [3:0] red,
    output reg [3:0] green,
    output reg [3:0] blue
);

    localparam H_VISIBLE = 640;  // Horizontal visible area (pixels)
    localparam H_FRONT   = 16;   // Horizontal front porch (pixels)
    localparam H_SYNC    = 96;   // Horizontal sync pulse width (pixels)
    localparam H_BACK    = 48;   // Horizontal back porch (pixels)
    localparam H_TOTAL   = 800;  // Total horizontal pixels (visible + blanking)

    localparam V_VISIBLE = 480;  // Vertical visible area (lines)
    localparam V_FRONT   = 10;   // Vertical front porch (lines)
    localparam V_SYNC    = 2;    // Vertical sync pulse width (lines)
    localparam V_BACK    = 33;   // Vertical back porch (lines)
    localparam V_TOTAL   = 525;  // Total vertical lines (visible + blanking)

    reg [19:0] h_cnt;
    reg [19:0] v_cnt;

    wire visible_area;
    wire left_half;

    assign visible_area = (h_cnt < H_VISIBLE) && (v_cnt < V_VISIBLE);
    assign left_half    = (h_cnt < (H_VISIBLE / 2));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            h_cnt <= 20'd0;
            v_cnt <= 20'd0;
        end else begin
            if (h_cnt == H_TOTAL - 1) begin
                h_cnt <= 20'd0;
                if (v_cnt == V_TOTAL - 1)
                    v_cnt <= 20'd0;
                else
                    v_cnt <= v_cnt + 20'd1;
            end else begin
                h_cnt <= h_cnt + 20'd1;
            end
        end
    end

    // Sync signals (active low)
    always @(*) begin
        hsync = ~((h_cnt >= H_VISIBLE + H_FRONT) &&
                  (h_cnt <  H_VISIBLE + H_FRONT + H_SYNC));

        vsync = ~((v_cnt >= V_VISIBLE + V_FRONT) &&
                  (v_cnt <  V_VISIBLE + V_FRONT + V_SYNC));
    end

    // RGB output
    always @(*) begin
        if (visible_area) begin
            if (left_half) begin
                red   = code[23:20];
                green = code[19:16];
                blue  = code[15:12];
            end else begin
                red   = code[11:8];
                green = code[7:4];
                blue  = code[3:0];
            end
        end else begin
            red   = 4'h0;
            green = 4'h0;
            blue  = 4'h0;
        end
    end

endmodule