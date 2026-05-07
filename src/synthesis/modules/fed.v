module fed(
    input  clk,
    input  rst_n,
    input  in,
    output reg out
);

reg in_prev;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        in_prev <= 1'b1;
        out     <= 1'b0;
    end else begin
        out     <= in_prev & ~in;   // falling edge
        in_prev <= in;
    end
end

endmodule