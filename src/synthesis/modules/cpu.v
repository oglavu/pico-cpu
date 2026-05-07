module cpu #(
  parameter ADDR_WIDTH = 6,
  parameter DATA_WIDTH = 16
) (
  input clk,
  input rst_n,
  input [DATA_WIDTH-1:0] in,
  input [DATA_WIDTH-1:0] mem,
`ifdef PDI
  input control,
  output status,
`endif
  output reg we,
  output [ADDR_WIDTH-1:0] addr,
  output [DATA_WIDTH-1:0] data,
  output [DATA_WIDTH-1:0] out,
  output [ADDR_WIDTH-1:0] pc,
  output [ADDR_WIDTH-1:0] sp  
  `ifdef DEBUG
  , output [DATA_WIDTH-1:0] dbg
  `endif
);

`ifdef DEBUG
assign dbg = ir_out[15:0];
`endif

/*-------- Instruction parsing --------*/
wire [3:0] op_code = ir_out[15:12];

wire dst_indirect = ir_out[11];
wire [2:0] dst_field = ir_out[10:8];

wire src1_indirect = has_dst ? ir_out[7] : ir_out[11];
wire [2:0] src1_field = has_dst ? ir_out[6:4] : ir_out[10:8];

wire src2_indirect = has_dst ? ir_out[3] : ir_out[7];
wire [2:0] src2_field = has_dst ? ir_out[2:0] : ir_out[6:4];

wire src3_indirect = ir_out[3];
wire [2:0] src3_field = ir_out[2:0];
/*--------------------------------------*/


/*-------- CPU components --------*/
localparam IR_WIDTH = 32;

wire null = 1'b0;

reg [IR_WIDTH-1:0]  ir_in;
wire [IR_WIDTH-1:0] ir_out;

reg [ADDR_WIDTH-1:0]  mar_in,   sp_in,  pc_in,    dst_in;
wire [ADDR_WIDTH-1:0] mar_out,  sp_out, pc_out,   dst_out;

reg [DATA_WIDTH-1:0]  mdr_in,   a_in,   srcA_in,  srcB_in,  out_in;
wire [DATA_WIDTH-1:0] mdr_out,  a_out,  srcA_out, srcB_out, out_out;

reg pc_ld, sp_ld, out_ld, ir_ld, mar_ld, mdr_ld, a_ld, dst_ld, srcA_ld, srcB_ld,
  pc_inc, sp_inc, sp_dec;

register #(.N(ADDR_WIDTH)) mar_inst(clk, rst_n, null, mar_ld, null,   null, null, null, null, null, mar_in, mar_out);
register #(.N(DATA_WIDTH)) mdr_inst(clk, rst_n, null, mdr_ld, null,   null, null, null, null, null, mdr_in, mdr_out);
register #(.N(ADDR_WIDTH))  sp_inst(clk, rst_n, null, sp_ld,  sp_inc, sp_dec, null, null, null, null,   sp_in,  sp_out);
register #(.N(IR_WIDTH))    ir_inst(clk, rst_n, null, ir_ld,  null,   null, null, null, null, null,  ir_in,  ir_out);
register #(.N(ADDR_WIDTH))  pc_inst(clk, rst_n, null, pc_ld,  pc_inc, null, null, null, null, null,pc_in,  pc_out);
register #(.N(DATA_WIDTH))   a_inst(clk, rst_n, null, a_ld,   null,   null, null, null, null, null,   a_in,   a_out);

register #(.N(ADDR_WIDTH))   dst_inst(clk, rst_n, null, dst_ld,  null, null, null, null, null, null, dst_in,    dst_out);
register #(.N(DATA_WIDTH))  srcA_inst(clk, rst_n, null, srcA_ld, null, null, null, null, null, null, srcA_in, srcA_out);
register #(.N(DATA_WIDTH))  srcB_inst(clk, rst_n, null, srcB_ld, null, null, null, null, null, null, srcB_in, srcB_out);
register #(.N(DATA_WIDTH))   out_inst(clk, rst_n, null, out_ld,  null, null, null, null, null, null, out_in,    out_out);

wire [DATA_WIDTH-1:0] alu_a = srcA_out, 
                      alu_b = srcB_out;
wire [DATA_WIDTH-1:0] alu_f;
reg [2:0] alu_oc;

alu #(.N(DATA_WIDTH)) alu_inst(
  .a(alu_a),
  .b(alu_b),
  .oc(alu_oc),
  .f(alu_f)
);

/*----------------------------------*/

/*-------- States & OCs --------*/
localparam OC_MOV = 4'h0,
  OC_ADD = 4'h1,
  OC_SUB = 4'h2,
  OC_MUL = 4'h3,
  OC_DIV = 4'h4,
  OC_IN  = 4'h7,
  OC_OUT = 4'h8,
  OC_BEQ = 4'h9,
  OC_STOP= 4'hF,
  OC_JSR = 4'hD,
  OC_RTS = 4'hE;

localparam ALU_ADD = 3'b000,
  ALU_SUB = 3'b001,
  ALU_MUL = 3'b010,
  ALU_DIV = 3'b011,
  ALU_NOT = 3'b100,
  ALU_XOR = 3'b101,
  ALU_OR  = 3'b110, 
  ALU_AND = 3'b111;

function [2:0] cpu_to_alu_oc;
  input [3:0] op_code;
  case (op_code)
    OC_ADD: cpu_to_alu_oc = ALU_ADD;
    OC_SUB: cpu_to_alu_oc = ALU_SUB;
    OC_MUL: cpu_to_alu_oc = ALU_MUL;
    OC_DIV: cpu_to_alu_oc = ALU_DIV;
    default: cpu_to_alu_oc = ALU_ADD;
  endcase
endfunction

wire is_mov  = (op_code == OC_MOV);
wire is_add  = (op_code == OC_ADD);
wire is_sub  = (op_code == OC_SUB);
wire is_mul  = (op_code == OC_MUL);
wire is_div  = (op_code == OC_DIV);
wire is_in   = (op_code == OC_IN);
wire is_out  = (op_code == OC_OUT);
wire is_beq  = (op_code == OC_BEQ);
wire is_stop = (op_code == OC_STOP);
wire is_jsr  = (op_code == OC_JSR);
wire is_rts  = (op_code == OC_RTS);

wire is_alu = is_add || is_sub || is_mul || is_div;
wire has_dst = is_mov || is_alu || is_in;
wire is_noarg = is_jsr || is_rts;
wire is_two_word = (op_code == OC_JSR || op_code == OC_BEQ); //?
wire[2:0] arg_num = get_arg_num(op_code);

function [1:0] get_arg_num;
  input [3:0] op_code;
  case (op_code)
    OC_MOV: get_arg_num = 2'd1;
    OC_BEQ, OC_ADD, OC_SUB, OC_MUL, OC_DIV: get_arg_num = 2'd2;
    OC_IN: get_arg_num = 2'd0;
    OC_OUT: get_arg_num = 2'd1;
    OC_JSR, OC_RTS: get_arg_num = 2'd0;
    OC_STOP: get_arg_num = 2'd3; // special case
    default: get_arg_num = 2'b00;
  endcase
endfunction

localparam S_FETCH_MAR_WORD1 = 0,
          S_FETCH_MDR_WORD1 = 1,
          S_FETCH_INTERMEDIATE = 2,
          S_FETCH_MAR_WORD2 = 3,
          S_FETCH_MDR_WORD2 = 4,
          S_DECODE_DST1 = 5,
          S_DECODE_DST2 = 6,
          S_DECODE_SRCA1 = 7,
          S_DECODE_SRCA2 = 8,
          S_DECODE_SRCA3 = 9,
          S_DECODE_SRCB1 = 10,
          S_DECODE_SRCB2 = 11,
          S_DECODE_SRCB3 = 12,
          S_DECODE_SRCC1 = 13,
          S_DECODE_SRCC2 = 14,
          S_DECODE_SRCC3 = 15,
          S_EXECUTE  = 16,
          S_WRITEBACK = 17,
          S_RMEM1 = 20,
          S_RMEM2 = 21,
          S_WMEM1 = 22,
          S_STOP_1 = 28,
          S_STOP_2 = 29,
          S_STOP_3 = 30,
          S_RESET = 31;
/*------------------------------*/

/*-------- Sequential Logic --------*/
reg [4:0] state_cur, state_next, 
  state_prev, state_prev_next;

always @(posedge clk, negedge rst_n) begin
  if (!rst_n) begin
    state_cur <= S_RESET;
    state_prev <= S_RESET;
  end else begin
    state_cur <= state_next;
    state_prev <= state_prev_next;
  end
end
/*----------------------------------*/

assign addr = mar_out;
assign data = mdr_out;
assign pc = pc_out;
assign sp = control;
assign out = out_out;
`ifdef PDI
assign status = (is_in && state_cur == S_EXECUTE);
`endif

/*-------- Combinational Logic --------*/
always @(*) begin
  // defaults every cycle
  {pc_ld, pc_inc, sp_ld, sp_inc, sp_dec, ir_ld, mar_ld, mdr_ld, a_ld, srcA_ld, srcB_ld, dst_ld, out_ld} = {16{1'b0}};

  we = 1'b0;
// `ifdef PDI
//   status = 1'b0;
// `endif
  alu_oc = 3'b000;

  a_in = a_out;
  dst_in = dst_out;
  srcA_in = srcA_out;
  srcB_in = srcB_out;
  mar_in = mar_out;
  mdr_in = mdr_out;
  sp_in = sp_out;
  out_in = out_out;
  pc_in  = pc_out;
  ir_in  = ir_out;
  
  state_next = state_cur;
  state_prev_next = state_prev;

  case (state_cur)
  S_RESET: begin
    pc_in = 6'h08; pc_ld = 1'b1;
    sp_in = 6'h3F; sp_ld = 1'b1;
    state_next = S_FETCH_MAR_WORD1;
  end

  S_RMEM1: begin
    state_next = S_RMEM2;
  end

  S_RMEM2: begin
    mdr_ld = 1'b1;  mdr_in = mem;
    state_next = state_prev;
  end

  S_WMEM1: begin
    we = 1'b1;
    state_next = state_prev;
  end

  S_FETCH_MAR_WORD1: begin
    mar_ld = 1'b1;  mar_in = pc_out;
    //a_ld = 1'b1;    a_in = 0;
    pc_inc = 1'b1;
    state_prev_next = S_FETCH_MDR_WORD1;
    state_next = S_RMEM1;
  end

  S_FETCH_MDR_WORD1: begin
    ir_ld = 1'b1;
    ir_in = {16'h0000, mdr_out};

    state_next = S_FETCH_INTERMEDIATE;    
  end

  S_FETCH_INTERMEDIATE: begin
    if (is_two_word) begin
      state_next = S_FETCH_MAR_WORD2; 
    end else if (has_dst) begin
      state_next = S_DECODE_DST1;
    end else if (arg_num > 0) begin
      state_next = S_DECODE_SRCA1;
    end else begin
      if (is_rts) begin
        state_next = S_DECODE_SRCA1;
      end
    end
  end

  S_FETCH_MAR_WORD2: begin
    mar_ld = 1'b1;  mar_in = pc_out;
    pc_inc = 1'b1;
    state_prev_next = S_FETCH_MDR_WORD2;
    state_next = S_RMEM1;
  end

  S_FETCH_MDR_WORD2: begin
    ir_ld = 1'b1;
    ir_in = {mdr_out, ir_out[15:0]};
    
    if (has_dst) begin
      state_next = S_DECODE_DST1;
    end else if (arg_num > 0) begin
      state_next = S_DECODE_SRCA1;
    end else begin
      state_next = S_EXECUTE;
    end
  end

  S_DECODE_DST1: begin
    dst_ld = 1'b1;  dst_in = dst_field;
    if (dst_indirect) begin
      mar_ld = 1'b1;  mar_in = dst_field;
      state_next = S_RMEM1;
      state_prev_next = S_DECODE_DST2;
    end else if (arg_num > 0) begin
      state_next = S_DECODE_SRCA1;
    end else begin
      state_next = S_EXECUTE;
    end
  end

  S_DECODE_DST2: begin
    dst_ld = 1'b1;  dst_in = mdr_out;
    if (arg_num > 0) begin
      state_next = S_DECODE_SRCA1;
    end else begin
      state_next = S_EXECUTE;
    end
  end

  S_DECODE_SRCA1: begin
    mar_ld = 1'b1; mar_in = (is_rts) ? sp_out+1 : {3'b0, src1_field};
    state_next = S_RMEM1;
    state_prev_next = S_DECODE_SRCA2;
  end

  S_DECODE_SRCA2: begin
    if (src1_indirect) begin
      mar_ld = 1'b1; mar_in = mdr_out;
      state_next = S_RMEM1;
      state_prev_next = S_DECODE_SRCA3;
    end else begin
      srcA_ld = 1'b1; srcA_in = mdr_out;
      if (arg_num > 1) begin
        state_next = S_DECODE_SRCB1;
      end else if (arg_num == 1 || is_rts) begin
        state_next = S_EXECUTE;
      end
    end
  end

  S_DECODE_SRCA3: begin
    srcA_ld = 1'b1; srcA_in = mdr_out;
    if (arg_num > 1) begin
      state_next = S_DECODE_SRCB1;
    end else if (arg_num == 1) begin
      state_next = S_EXECUTE;
    end
  end

  S_DECODE_SRCB1: begin
    mar_ld = 1'b1; mar_in = src2_field;
    state_next = S_RMEM1;
    state_prev_next = S_DECODE_SRCB2;
  end

  S_DECODE_SRCB2: begin
    if (src2_indirect) begin
      mar_ld = 1'b1; mar_in = mdr_out;
      state_next = S_RMEM1;
      state_prev_next = S_DECODE_SRCB3;
    end else begin
      srcB_ld = 1'b1; srcB_in = mdr_out;
      if (arg_num > 2) begin
        state_next = S_DECODE_SRCC1;
      end else if (arg_num == 2) begin
        state_next = S_EXECUTE;
      end
    end
  end

  S_DECODE_SRCB3: begin
    srcB_ld = 1'b1; srcB_in = mdr_out;
    if (arg_num > 2) begin
      state_next = S_DECODE_SRCC1;
    end else if (arg_num == 2) begin
      state_next = S_EXECUTE;
    end
  end

  S_DECODE_SRCC1: begin
    mar_ld = 1'b1; mar_in = src3_field;
    state_next = S_RMEM1;
    state_prev_next = S_DECODE_SRCC2;
  end

  S_DECODE_SRCC2: begin
    if (src3_indirect) begin
      mar_ld = 1'b1; mar_in = mdr_out;
      state_next = S_RMEM1;
      state_prev_next = S_DECODE_SRCC3;
    end else begin
      dst_ld = 1'b1; dst_in = mdr_out;
      state_next = S_EXECUTE;
    end
  end

  S_DECODE_SRCC3: begin
    dst_ld = 1'b1; dst_in = mdr_out;
    state_next = S_EXECUTE;
  end

  S_EXECUTE: begin
    if (is_alu) begin
      alu_oc = cpu_to_alu_oc(op_code);
      a_ld = 1'b1; a_in = alu_f;
    end else if (is_in) begin
`ifdef PDI
      if (control) begin
        a_ld = 1'b1; a_in = in;
      end
`else
      a_ld = 1'b1; a_in = in;
`endif
    end else if (is_mov) begin
      a_ld = 1'b1; a_in = srcA_out;
    end else if (is_out) begin
      out_ld = 1'b1; out_in = srcA_out;
    end else if (is_jsr) begin
      // push PC to stack
      sp_dec = 1'b1; 
      mar_ld = 1'b1; mar_in = sp_out;
      mdr_ld = 1'b1; mdr_in = pc_out;
      pc_ld = 1'b1; pc_in = ir_out[ADDR_WIDTH-1+16:16];
    end else if (is_rts) begin
      // return address is in srcA_out
      pc_ld = 1'b1; pc_in = srcA_out;
      sp_inc = 1'b1;
    end else if (is_beq) begin
      alu_oc = ALU_XOR;
      a_ld = 1'b1; a_in = alu_f;
      if (alu_f == 0) begin
        pc_ld = 1'b1; pc_in = ir_out[ADDR_WIDTH-1+16:16];
      end
    end

`ifdef PDI
    if (is_in && !control) begin
      state_next = S_EXECUTE;
    end else
`endif
    if (has_dst) begin
      state_next = S_WRITEBACK;
    end else if (is_jsr) begin
      state_next = S_WMEM1;
      state_prev_next = S_FETCH_MAR_WORD1;
    end else if (is_stop) begin
      state_next = S_STOP_1;
    end else begin
      state_next = S_FETCH_MAR_WORD1;
    end
  end

  S_WRITEBACK: begin
      mar_ld = 1'b1; mar_in = dst_out;
      mdr_ld = 1'b1; mdr_in = a_out;
      state_prev_next = S_FETCH_MAR_WORD1;
      state_next = S_WMEM1;
  end

  S_STOP_1: begin
    if (ir_out[11:8] != 4'h0) begin
      out_ld = 1'b1; out_in = srcA_out;
    end
    state_next = S_STOP_2;
  end

  S_STOP_2: begin
    if (ir_out[7:4] != 4'h0) begin
      out_ld = 1'b1; out_in = srcB_out;
    end
    state_next = S_STOP_3;
  end

  S_STOP_3: begin
    if (ir_out[3:0] != 4'h0) begin
      out_ld = 1'b1; out_in = dst_out;
    end
    state_next = S_STOP_3;
  end
  default: 
    state_next = S_RESET;

  endcase
end

endmodule