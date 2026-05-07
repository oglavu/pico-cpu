module alu #(
  parameter N = 4
) (
  input wire [2:0] oc,
  input wire [N-1:0] a,
  input wire [N-1:0] b,
  output reg [N-1:0] f
);

  localparam oc_add = 3'b000;
  localparam oc_sub = 3'b001;
  localparam oc_mul = 3'b010;
  localparam oc_div = 3'b011;
  localparam oc_not = 3'b100;
  localparam oc_xor = 3'b101;
  localparam oc_or  = 3'b110;
  localparam oc_and = 3'b111;

  always @(*) begin
    f = {N{1'b0}};
    case (oc)
      oc_add: f = a + b;
      oc_sub: f = a - b;
      oc_mul: f = a * b;
      oc_div: f = a / b;
      oc_not: f = ~a;
      oc_xor: f = a ^ b;
      oc_or : f = a | b;
      oc_and: f = a & b;
      default: f = a;
    endcase
    
  end



endmodule