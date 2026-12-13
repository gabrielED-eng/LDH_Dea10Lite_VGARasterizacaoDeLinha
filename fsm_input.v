`define I0 2'b00
`define I1 2'b01
`define I2 2'b10
`define IF 2'b11

module fsm_input(
	input clk,
	input rst,
	input [9:0] data,
	input enter,
	output reg [9:0] x0,
	output reg [9:0] y0,
	output reg [9:0] x1,
	output reg [9:0] y1,
	output done
);

	reg [1:0] state;
	reg [1:0] nextstate;

	always @(posedge clk or posedge rst) begin
		if (rst) 
			state <= `I0;
		else
			state <= nextstate;
	end
	
	always @(*) begin
		case (state)
			`I0: begin
				if (enter)
					x0 = data;
					state = `I1;
			end
			`I1: begin
				if (enter)
					y0 = data;
					state = `I2;
			end
			`I2: begin
				if (enter)
					x1 = data;
					state = `IF;
			end
			`IF: begin
				if (enter)
					y1 = data;
					state = `I0;
			end
		endcase
	end
	
	assign done = ((state == `IF) && enter);

endmodule 