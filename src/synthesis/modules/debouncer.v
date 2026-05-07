module debouncer #(
  parameter COUNT = 255
) (
  input clk, 
  input rst_n, 
  input in, 
  output reg out
);

  reg [1:0] ff_reg;
  reg [7:0] cnt_reg;

  assign in_changed = (ff_reg[0] ^ ff_reg[1]);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ff_reg <= 2'b00;
      cnt_reg <= 8'h00;
      out <= 1'b0;
    end else begin
      ff_reg <= {ff_reg[0], in};
      cnt_reg <= (in_changed) ? 0 : (cnt_reg + 1'b1);

      if (cnt_reg == COUNT) 
        out <= ff_reg[1];
    end
  end

endmodule