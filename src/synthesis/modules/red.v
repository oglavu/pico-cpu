module red(
    input clk,
    input rst_n,
    input in,
    output reg out
);

reg in_prev;

always @(posedge clk) begin
    if (!rst_n) begin
        in_prev <= 1'b0;
        out <= 1'b0;
    end else begin
        in_prev <= in;
        out <= in & ~in_prev;
    end
end

endmodule