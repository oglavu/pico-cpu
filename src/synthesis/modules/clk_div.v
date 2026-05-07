module clk_div(
  input clk_in,
  input rst_n,
  output reg clk_out
);

  parameter DIVISOR = 50_000_000;  // 50M
  localparam N = $clog2(DIVISOR);
  
  reg [N-1:0] counter;
  
  always @(posedge clk_in or negedge rst_n) begin
    if (!rst_n) begin
      counter <= {N{1'b0}};
      clk_out <= 1'b0;
    end else begin
      if (counter == DIVISOR - 1) begin
        counter <= {N{1'b0}};
        clk_out <= ~clk_out;
      end else begin
        counter <= counter + 1'b1;
      end
    end
  end

endmodule
