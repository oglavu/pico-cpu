module cpu_old #(
  parameter ADDR_WIDTH = 6,
  parameter DATA_WIDTH = 16
) (
  input clk,
  input rst_n,
  input [DATA_WIDTH-1:0] in,
  input [DATA_WIDTH-1:0] mem,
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
  wire [3:0] op_code;
  wire [2:0] op_arg [0:2];
  wire addr_type [0:2];

  assign op_code = ir_out[15:12];
  
  assign addr_type[0] = ir_out[11];
  assign op_arg[0] = ir_out[10:8];
  
  assign addr_type[1] = ir_out[7];
  assign op_arg[1] = ir_out[6:4];
  
  assign addr_type[2] = ir_out[3];
  assign op_arg[2] = ir_out[2:0];
/*--------------------------------------*/

  parameter IR_WIDTH = 32;

  reg [DATA_WIDTH-1:0] mdr_in, a_in, src_in [0:2];
  reg [ADDR_WIDTH-1:0] mar_in, sp_in, pc_in, dst_in, out_in;
  reg [IR_WIDTH-1:0] ir_in;

  wire [ADDR_WIDTH-1:0] mar_out, dst_out, pc_out, sp_out; 
  wire [DATA_WIDTH-1:0] mdr_out, a_out, src_out [0:2], out_out;
  wire [IR_WIDTH-1:0] ir_out;
  
  wire [1:0] idx_out, slot_out;

  wire null;
  assign null = 1'b0;

  assign pc = pc_out;
  assign sp = state_cur;
  assign out = out_out;

  register #(.N(ADDR_WIDTH)) mar_inst(clk, rst_n, null, mar_ld, null,   null, null, null, null, null, mar_in, mar_out);
  register #(.N(DATA_WIDTH)) mdr_inst(clk, rst_n, null, mdr_ld, null,   null, null, null, null, null, mdr_in, mdr_out);
  register #(.N(ADDR_WIDTH))  sp_inst(clk, rst_n, null, sp_ld,  null,   null, null, null, null, null,   sp_in,  sp_out);
  register #(.N(IR_WIDTH))    ir_inst(clk, rst_n, null, ir_ld,  null,   null, null, null, null, null,  ir_in,  ir_out);
  register #(.N(ADDR_WIDTH))  pc_inst(clk, rst_n, null, pc_ld,  pc_inc, null, null, null, null, null,pc_in,  pc_out);
  register #(.N(DATA_WIDTH))   a_inst(clk, rst_n, null, a_ld,   null,   null, null, null, null, null,   a_in,   a_out);

  register #(.N(ADDR_WIDTH))   dst_inst(clk, rst_n, null, dst_ld,  null, null, null, null, null, null, dst_in,    dst_out);
  register #(.N(DATA_WIDTH))  src1_inst(clk, rst_n, null, src_ld[0], null, null, null, null, null, null, src_in[0], src_out[0]);
  register #(.N(DATA_WIDTH))  src2_inst(clk, rst_n, null, src_ld[1], null, null, null, null, null, null, src_in[1], src_out[1]);
  register #(.N(DATA_WIDTH))  src3_inst(clk, rst_n, null, src_ld[2], null, null, null, null, null, null, src_in[2], src_out[2]); 
  register #(.N(DATA_WIDTH))   out_inst(clk, rst_n, null, out_ld,  null, null, null, null, null, null, out_in,    out_out);

  register #(.N(2))   idx_inst(clk, rst_n, idx_cl,  null, idx_inc,  null, null, null, null, null, null, idx_out); 
  register #(.N(2))  slot_inst(clk, rst_n, slot_cl, null, slot_inc, null, null, null, null, null, null, slot_out); 

  assign addr = mar_out;
  assign data = mdr_out;

  wire [DATA_WIDTH-1:0] alu_a, alu_b;
  wire [DATA_WIDTH-1:0] alu_f;
  reg [2:0] alu_oc;

  assign alu_a = src_out[0];
  assign alu_b = src_out[1];

  alu #(.N(DATA_WIDTH)) alu_inst(
    .a(alu_a),
    .b(alu_b),
    .oc(alu_oc),
    .f(alu_f)
  );

  localparam OC_MOV = 4'h0,
           OC_ADD = 4'h1,
           OC_SUB = 4'h2,
           OC_MUL = 4'h3,
           OC_DIV = 4'h4,
           OC_IN  = 4'h7,
           OC_OUT = 4'h8,
           OC_STOP= 4'hF,
           OC_JSR = 4'hD,
           OC_RTS = 4'hE;

  localparam S_IF1 = 0,
           S_IF2 = 1,
           S_IF3 = 2,
           S_IF4 = 3,
           S_ID1 = 4,
           S_ID2 = 5,
           S_EX  = 6,
           S_WB1 = 7,
           S_WB2 = 8,
           S_RMEM1 = 10,
           S_RMEM2 = 11,
           S_RMEM3 = 12,
           S_RMEM4 = 13,
           S_WMEM1 = 14,
           S_WMEM2 = 15,
           S_RESET = 20,
           S_STOP = 21,
           S_STOP_2 = 22,
           S_STOP_3 = 23;

  reg pc_inc, pc_ld,
    idx_inc, idx_cl,
    slot_inc, slot_cl,
    sp_ld,
    out_ld,
    ir_ld,
    mar_ld,
    mdr_ld,
	  a_ld,
    dst_ld,
    src_ld [0:2];
  reg [4:0] state_cur, state_next, state_prev, state_prev_next;

  always @(posedge clk, negedge rst_n) begin
    if (!rst_n) begin
      state_cur <= S_RESET;
      state_prev <= S_RESET;
    end else begin
      state_cur <= state_next;
      state_prev <= state_prev_next;
    end
  end

  wire [1:0] operand_n;
  wire [1:0] stop_operand_n;
  wire hasDst, isI2W, noArgInstr;

  assign operand_n = (op_code == OC_MOV) 
    ? 2 
    : (op_code == OC_IN || op_code == OC_OUT) 
      ? 1
      : 3; // alu
  assign hasDst = (op_code == OC_MOV || op_code == OC_ADD || op_code == OC_SUB || op_code == OC_MUL || op_code == OC_DIV || op_code == OC_IN) ? 1'b1 : 1'b0;
  assign isI2W = (mdr_out[15:12] == OC_JSR) ? 1'b1 : 1'b0; // Be careful to use isI2W when MDR contains instruction
  assign noArgInstr = (op_code == OC_JSR || op_code == OC_RTS) ? 1'b1 : 1'b0;


  always @(*) begin
    // defaults every cycle
    we = 1'b0;
    pc_ld  = 1'b0; pc_inc = 1'b0;
    idx_cl = 1'b0; idx_inc = 1'b0;
    slot_cl = 1'b0; slot_inc = 1'b0;
    sp_ld = 1'b0;
    ir_ld  = 1'b0;
    mar_ld = 1'b0;
    mdr_ld = 1'b0;
	  a_ld = 1'b0;
	  src_ld[0] = 1'b0;
	  src_ld[1] = 1'b0;
	  src_ld[2] = 1'b0;
	  dst_ld = 1'b0;
    out_ld = 1'b0;

    alu_oc = 3'b000;

	  a_in = a_out;
	  dst_in = dst_out;
	  src_in[0] = src_out[0];
	  src_in[1] = src_out[1];
	  src_in[2] = src_out[2];
    mar_in = mar_out;
    mdr_in = mdr_out;
    pc_in  = pc_out;
    ir_in  = ir_out;
    
    state_next = state_cur;
	  state_prev_next = state_prev;
	 
    case (state_cur)
      S_RESET: begin
        pc_in = 6'h08; pc_ld = 1'b1;
        sp_in = 6'h3F; sp_ld = 1'b1;
        state_next = S_IF1;
      end
      /*-------- Memory Load --------*/
      S_RMEM1: begin
        state_next = S_RMEM2;
      end
      S_RMEM2: begin
        // address is already in MAR from previous state
        mdr_in = mem;
        mdr_ld = 1'b1;
        if (addr_type[idx_out-1] 
              && (hasDst == 0 || idx_out != 1)) begin
          // indir
          mar_in = mem[ADDR_WIDTH-1:0];
          mar_ld = 1'b1;
          state_next = S_RMEM3;
        end else begin
          // dir
          state_next = state_prev;
          // wanted data will be in MDR in next cycle
        end
      end
      S_RMEM3: begin
        state_next = S_RMEM4;
      end
      S_RMEM4: begin
        mdr_in = mem;
        mdr_ld = 1'b1;
        state_next = state_prev;
        // wanted data will be in MDR in next cycle
      end
      /*------------------------------*/
      S_IF1: begin
        mar_ld = 1'b1; mar_in = pc_out;
        pc_inc = 1'b1;
        idx_cl = 1'b1;
        slot_cl = 1'b1;
        a_ld = 1'b1; a_in = 0;
        src_ld[0] = 1'b1; src_in[0] = 0; 
        src_ld[1] = 1'b1; src_in[1] = 0;
        src_ld[2] = 1'b1; src_in[2] = 0;
        state_prev_next = S_IF2;
        state_next = S_RMEM1;
      end

      S_IF2: begin
        ir_ld = 1'b1;
        ir_in = {16'h0000, mdr_out};
        state_next = (isI2W) ? S_IF3 : S_ID1;
      end

      S_IF3: begin
        mar_ld = 1'b1; mar_in = pc_out;
        pc_inc = 1'b1;
        state_prev_next = S_IF4;
        state_next = S_RMEM1;
      end

      S_IF4: begin
        ir_ld = 1'b1;
        ir_in = {mdr_out, ir_out[15:0]};
        state_next = S_ID1;
      end

      S_ID1: begin
        if (noArgInstr) begin
          case(op_code)
            OC_JSR: begin
              // push PC to stack
              mar_in = sp_out; mar_ld = 1'b1;
              mdr_in = pc_out; mdr_ld = 1'b1;
              sp_in = sp_out - 1; sp_ld = 1'b1;
              pc_in = ir_out[21:16]; pc_ld = 1'b1;
              state_prev_next = S_IF1;
              state_next = S_WMEM1;
            end
            OC_RTS: begin
              // pop PC from stack
              mar_in = sp_out + 1; mar_ld = 1'b1;
              sp_in = sp_out + 1; sp_ld = 1'b1;
              state_prev_next = S_WB1;
              state_next = S_RMEM1;
            end
          endcase
        end else if (hasDst && idx_out == 0 && addr_type[0] == 1'b0) begin
          dst_in = op_arg[0];
          dst_ld = 1'b1;
          state_next = (idx_out+1 >= operand_n) ? S_EX : S_ID1;
        end else begin
          mar_in = op_arg[idx_out];
          mar_ld = 1'b1;
          state_prev_next = S_ID2;
          state_next = S_RMEM1;
        end
        idx_inc = 1'b1;
      end

      S_ID2: begin
        if (idx_out == 1 && hasDst && addr_type[0] == 1'b1) begin
          dst_in = mdr_out[ADDR_WIDTH-1:0];
          dst_ld = 1'b1;
        end else begin 
          slot_inc = 1'b1;
          src_in[slot_out] = mdr_out;
          src_ld[slot_out] = 1'b1;
        end
        state_next = (idx_out >= operand_n) ? S_EX : S_ID1;
      end

      S_EX: begin
        case (op_code)
          OC_ADD: begin alu_oc = 3'b000; a_ld = 1'b1; end
          OC_SUB: begin alu_oc = 3'b001; a_ld = 1'b1; end
          OC_MUL: begin alu_oc = 3'b010; a_ld = 1'b1; end
          OC_DIV: begin alu_oc = 3'b011; a_ld = 1'b1; end
          default: alu_oc = 3'b111;
        endcase

		    a_in = alu_f;

        state_next = S_WB1;
      end

      S_WB1: begin
        if (op_code == OC_STOP) begin
          if (ir_out[11:8] != 4'h0) begin
            out_in = src_out[0]; out_ld = 1'b1;
          end
          state_next = S_STOP_2;
        end else if (hasDst) begin
          mar_in = dst_out;
          mar_ld = 1'b1;
          mdr_in = (op_code == OC_IN) 
            ? in 
            : (op_code == OC_MOV)
              ? src_out[0]
              : a_out;
          mdr_ld = 1'b1;
          state_prev_next = S_IF1;
          state_next = S_WMEM1;
        end else if (op_code == OC_OUT) begin
          out_in = src_out[0]; out_ld = 1'b1;
          state_next = S_IF1;
        end else if (op_code == OC_RTS) begin 
          pc_in = mdr_out; pc_ld = 1'b1;
          state_next = S_IF1;
        end else
          state_next = S_IF1;
      end

      S_WMEM1: begin
        we = 1'b1;
        state_next = state_prev;
      end

      S_STOP_2: begin
        if (ir_out[7:4] != 4'h0) begin
          out_in = src_out[1]; out_ld = 1'b1;
        end
        state_next = S_STOP_3;
      end

      S_STOP_3: begin
        if (ir_out[3:0] != 4'h0) begin
          out_in = src_out[2]; out_ld = 1'b1;
        end
        state_next = S_STOP;
      end
      
      S_STOP:
        state_next = S_STOP;
      default:
        state_next = S_STOP;
    endcase
  end
  

endmodule