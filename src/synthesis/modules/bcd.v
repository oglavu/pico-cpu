module bcd(
    input [5:0] in,
    output reg [3:0] ones,
    output reg [3:0] tens
);

    always @(*) begin
        case(in)
            6'd0:  {tens, ones} = 8'h00;
            6'd1:  {tens, ones} = 8'h01;
            6'd2:  {tens, ones} = 8'h02;
            6'd3:  {tens, ones} = 8'h03;
            6'd4:  {tens, ones} = 8'h04;
            6'd5:  {tens, ones} = 8'h05;
            6'd6:  {tens, ones} = 8'h06;
            6'd7:  {tens, ones} = 8'h07;
            6'd8:  {tens, ones} = 8'h08;
            6'd9:  {tens, ones} = 8'h09;
            6'd10: {tens, ones} = 8'h10;
            6'd11: {tens, ones} = 8'h11;
            6'd12: {tens, ones} = 8'h12;
            6'd13: {tens, ones} = 8'h13;
            6'd14: {tens, ones} = 8'h14;
            6'd15: {tens, ones} = 8'h15;
            6'd16: {tens, ones} = 8'h16;
            6'd17: {tens, ones} = 8'h17;
            6'd18: {tens, ones} = 8'h18;
            6'd19: {tens, ones} = 8'h19;
            6'd20: {tens, ones} = 8'h20;
            6'd21: {tens, ones} = 8'h21;
            6'd22: {tens, ones} = 8'h22;
            6'd23: {tens, ones} = 8'h23;
            6'd24: {tens, ones} = 8'h24;
            6'd25: {tens, ones} = 8'h25;
            6'd26: {tens, ones} = 8'h26;
            6'd27: {tens, ones} = 8'h27;
            6'd28: {tens, ones} = 8'h28;
            6'd29: {tens, ones} = 8'h29;
            6'd30: {tens, ones} = 8'h30;
            6'd31: {tens, ones} = 8'h31;
            6'd32: {tens, ones} = 8'h32;
            6'd33: {tens, ones} = 8'h33;
            6'd34: {tens, ones} = 8'h34;
            6'd35: {tens, ones} = 8'h35;
            6'd36: {tens, ones} = 8'h36;
            6'd37: {tens, ones} = 8'h37;
            6'd38: {tens, ones} = 8'h38;
            6'd39: {tens, ones} = 8'h39;
            6'd40: {tens, ones} = 8'h40;
            6'd41: {tens, ones} = 8'h41;
            6'd42: {tens, ones} = 8'h42;
            6'd43: {tens, ones} = 8'h43;
            6'd44: {tens, ones} = 8'h44;
            6'd45: {tens, ones} = 8'h45;
            6'd46: {tens, ones} = 8'h46;
            6'd47: {tens, ones} = 8'h47;
            6'd48: {tens, ones} = 8'h48;
            6'd49: {tens, ones} = 8'h49;
            6'd50: {tens, ones} = 8'h50;
            6'd51: {tens, ones} = 8'h51;
            6'd52: {tens, ones} = 8'h52;
            6'd53: {tens, ones} = 8'h53;
            6'd54: {tens, ones} = 8'h54;
            6'd55: {tens, ones} = 8'h55;
            6'd56: {tens, ones} = 8'h56;
            6'd57: {tens, ones} = 8'h57;
            6'd58: {tens, ones} = 8'h58;
            6'd59: {tens, ones} = 8'h59;
            6'd60: {tens, ones} = 8'h60;
            6'd61: {tens, ones} = 8'h61;
            6'd62: {tens, ones} = 8'h62;
            6'd63: {tens, ones} = 8'h63;
            default: {tens, ones} = 8'h00;
        endcase
    end

endmodule
