//`include "altera_mf.v"

module memory #(
  parameter FILE_NAME  = "mem_init.mif",
  parameter ADDR_WIDTH = 6,
  parameter DATA_WIDTH = 16
) (
  input                      clk,
  input                      rst_n,
  input                      we,
  input  [ADDR_WIDTH-1:0]    addr,
  input  [DATA_WIDTH-1:0]    data_in,
  output [DATA_WIDTH-1:0]    data_out
);

  wire [DATA_WIDTH-1:0] q_int;

  altsyncram altsyncram_component (
    .clock0          (clk),
    .address_a       (addr),
    .data_a          (data_in),
    .wren_a          (we),
    .q_a             (q_int),

    // unused ports
    .aclr0           (1'b0),
    .aclr1           (1'b0),
    .address_b       (1'b1),
    .addressstall_a  (1'b0),
    .addressstall_b  (1'b0),
    .byteena_a       (1'b1),
    .byteena_b       (1'b1),
    .clock1          (1'b1),
    .clocken0        (1'b1),
    .clocken1        (1'b1),
    .clocken2        (1'b1),
    .clocken3        (1'b1),
    .data_b          (1'b1),
    .eccstatus       (),
    .q_b             (),
    .rden_a          (1'b1),
    .rden_b          (1'b1),
    .wren_b          (1'b0)
  );
  defparam
    altsyncram_component.operation_mode              = "SINGLE_PORT",
    altsyncram_component.width_a                     = DATA_WIDTH,
    altsyncram_component.widthad_a                   = ADDR_WIDTH,
    altsyncram_component.numwords_a                 = (1 << ADDR_WIDTH),
    altsyncram_component.outdata_reg_a              = "UNREGISTERED",
    altsyncram_component.read_during_write_mode_port_a = "NEW_DATA_NO_NBE_READ",
    altsyncram_component.power_up_uninitialized     = "FALSE",
    altsyncram_component.init_file                  = FILE_NAME,
    altsyncram_component.intended_device_family     = "Cyclone III",
    altsyncram_component.lpm_type                   = "altsyncram";

  // optional reset masking for q only
  assign data_out = rst_n ? q_int : {DATA_WIDTH{1'b0}};

endmodule