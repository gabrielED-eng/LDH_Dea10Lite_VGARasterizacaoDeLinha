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
	output done,
	output [3:0] out_state
);
	reg i_latch;
	reg i_active;
	reg [1:0] state;
	reg [1:0] nextstate;

	always @(posedge clk or posedge rst) begin
		if (rst) begin 
			state <= `I0;
			i_latch <= 0;
			i_active <= 0;
		end else begin
			state <= nextstate;
			i_active <= 0;
			
			if (enter) begin
				if (i_latch == 0) begin
					i_latch <= 1;
					i_active <= 1;
				end
			end else begin
				i_latch <= 0;
			end
		end
	end
	
	always @(*) begin
		case (state)
			`I0: begin
				if (i_active) begin
						x0 = data;
						nextstate = `I1;
				end else begin
					nextstate = `I0;
				end
			end
			`I1: begin
				if (i_active) begin
						y0 = data;
						nextstate = `I2;
				end else begin
					nextstate = `I1;
				end
			end
			`I2: begin
				if (i_active) begin
						x1 = data;
						nextstate = `IF;
				end else begin
					nextstate = `I2;
				end
			end
			`IF: begin
				if (i_active) begin
						y1 = data;
						nextstate = `I0;
				end else begin
					nextstate = `IF;
				end
			end
		endcase
	end
	
	assign done = ((state == `IF) && i_active);
	assign out_state = {2'b00,state[1:0]};
endmodule 