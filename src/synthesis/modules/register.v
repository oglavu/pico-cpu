module register #(
  parameter N = 4
) (
  input clk, input rst_n,
  input cl, ld, inc, dec, sr, ir, sl, il,
  input [N-1:0] in,
  output [N-1:0] out
);

  reg [N-1:0] q_reg, q_next;

  assign out = q_reg;

  always @(posedge clk, negedge rst_n) begin
    if (!rst_n) begin
      q_reg <= {N{1'b0}};
    end
    else begin
      q_reg <= q_next;
    end
  end

  always @(*) begin
    q_next = q_reg;

    if (cl)      q_next = {N{1'b0}};
    else if (ld) q_next = in;
    else if (inc)q_next = q_reg + 1;
    else if (dec)q_next = q_reg - 1;
    else if (sr) begin 
        q_next = q_reg >> 1;
        q_next[N-1] = ir;
      end
    else if (sl) begin 
        q_next = q_reg << 1;
        q_next[0] = il;
      end

  end
  
endmodule