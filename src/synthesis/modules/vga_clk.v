module vga_clk (
    input wire clk_in,
    input wire rst_n,
    output reg clk_out
);

    // Divide by 2
    always @(posedge clk_in or negedge rst_n) begin
        if (!rst_n)
            clk_out <= 1'b0;
        else
            clk_out <= ~clk_out;
    end

endmodule