module top #(
  parameter DIVISOR = 50_000_000,
  parameter FILE_NAME = "mem_init.mif",
  parameter ADDR_WIDTH = 6,
  parameter DATA_WIDTH = 16
)(
  input clk,
`ifdef PDI
  input [1:0] kbd,
  output [13:0] mnt,
`endif
  input [2:0] btn,
  input [9:0] sw,
  output [9:0] led,
  output [27:0] hex
);

  wire clk_cpu;
  wire cpu_we;
`ifdef PDI
  wire cpu_status;
  wire cpu_control;
`endif
  wire rst_n = sw[9];
  wire [ADDR_WIDTH-1:0] cpu_addr, cpu_pc, cpu_sp;
  wire [DATA_WIDTH-1:0] cpu_data_in, cpu_data_out;
  wire [DATA_WIDTH-1:0] cpu_in, cpu_out;

`ifdef PDI  
  wire ps2_clk = kbd[0];
  wire ps2_data = kbd[1];
`endif

`ifdef DEBUG
  wire [DATA_WIDTH-1:0] cpu_dbg;
`endif

  clk_div #(.DIVISOR(DIVISOR)) clk_div_inst (
    .clk_in(clk),
    .rst_n(rst_n),
    .clk_out(clk_cpu)
  );

  memory #(
    .FILE_NAME(FILE_NAME),
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) memory_inst (
    .clk(clk_cpu),
    .rst_n(rst_n),
    .we(cpu_we),
    .addr(cpu_addr),
    .data_in(cpu_data_out),
    .data_out(cpu_data_in)
  );

  cpu #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) cpu_inst (
    .clk(clk_cpu),
    .rst_n(rst_n),
    .in(cpu_in),
    .mem(cpu_data_in),
    .we(cpu_we),
`ifdef PDI
    .control(cpu_control),
    .status(cpu_status),
`endif
    .addr(cpu_addr),
    .data(cpu_data_out),
    .out(cpu_out),
    .pc(cpu_pc),
    .sp(cpu_sp)
    `ifdef DEBUG
    , .dbg(cpu_dbg)
    `endif
  );

`ifdef PDI

wire [15:0] ps2_code;
wire [23:0] vga_code;

ps2 ps2_inst (
  .clk(clk),
  .rst_n(rst_n),
  .ps2_clk(ps2_clk),
  .ps2_data(ps2_data),
  .code(ps2_code)
);

scan_codes scan_codes_inst (
  .clk(clk),
  .rst_n(rst_n),
  .code(ps2_code),
  .status(cpu_status),
  .control(cpu_control),
  .num(cpu_in)
);

color_codes color_codes_inst (
  .num(cpu_out),
  .code(vga_code)
);

wire clk_vga;

vga_clk vga_clk_inst (
  .clk_in(clk),
  .rst_n(rst_n),
  .clk_out(clk_vga)
);

vga vga_inst (
  .clk(clk_vga),
  .rst_n(rst_n),
  .code(vga_code),
  .hsync(mnt[13]),
  .vsync(mnt[12]),
  .red(mnt[11:8]),
  .green(mnt[7:4]),
  .blue(mnt[3:0])
);

`endif

  `ifdef DEBUG
  ssd ssd_0 (
    .in(ps2_code[3:0]),
    .out(hex[6:0])
  );

  ssd ssd_1 (
    .in(ps2_code[7:4]),
    .out(hex[13:7])
  );

  ssd ssd_2 (
    .in(ps2_code[11:8]),
    .out(hex[20:14])
  );

  ssd ssd_3 (
    .in(ps2_code[15:12]),
    .out(hex[27:21])
  );

  assign led = {cpu_pc[4:0], cpu_out[4:0]};

  `else
  wire [3:0] pc_ones, pc_tens, sp_ones, sp_tens;
  ssd ssd_0 (
    .in(pc_ones),
    .out(hex[6:0])
  );

  ssd ssd_1 (
    .in(pc_tens),
    .out(hex[13:7])
  );

  ssd ssd_2 (
    .in(sp_ones),
    .out(hex[20:14])
  );

  ssd ssd_3 (
    .in(sp_tens),
    .out(hex[27:21])
  );

  bcd bcd_inst1 (
    .in(cpu_pc),
    .ones(pc_ones),
    .tens(pc_tens)
  );

  bcd bcd_inst2 (
    .in(cpu_sp),
    .ones(sp_ones),
    .tens(sp_tens)
  );

`ifdef PDI
  assign led = {{(10-6){1'b0}}, cpu_status, cpu_out[4:0]};
`else
  assign led = {{(10-5){1'b0}}, cpu_out[4:0]};
  assign cpu_in = {{(DATA_WIDTH-4){1'b0}}, sw[3:0]};
`endif
  `endif

endmodule