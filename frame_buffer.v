module frame_buffer
#(
	parameter COLOR_DEPTH = 1,
	parameter BUFFER_WIDTH = 640,
	parameter BUFFER_HEIGHT = 480,
	
	//parametros calculados em tempo de compilação
	parameter DEPTH    = BUFFER_WIDTH * BUFFER_HEIGHT,
	parameter ADDR_LEN = $clog2(BUFFER_WIDTH * BUFFER_HEIGHT),
	parameter X_LEN = $clog2(BUFFER_WIDTH),
	parameter Y_LEN = $clog2(BUFFER_HEIGHT)
)(
	input 				wr_clk,
	input 				rd_clk,
	input					rst,

	input					wr_enable,
	input 		[(COLOR_DEPTH - 1): 0] wr_data,
	input 		[(X_LEN)-1:0] x_in,
	input 		[(Y_LEN)-1:0] y_in,
	input 		[(X_LEN)-1:0] x_out,
	input 		[(Y_LEN)-1:0] y_out,
	
	output reg	[(COLOR_DEPTH - 1):0] rd_data,
	output reg	clearing 
);


	reg [(COLOR_DEPTH-1):0] buffer [0:DEPTH-1];
	wire [(ADDR_LEN-1):0] wr_addr;
	wire [(ADDR_LEN-1):0] rd_addr;
	reg  [(ADDR_LEN-1):0] clr_addr;
	
	//calculo de endereço
	assign wr_addr = x_in + (y_in * BUFFER_WIDTH);
	assign rd_addr = x_out + (y_out * BUFFER_WIDTH);
	
	//varredura de limpeza
	always @(posedge wr_clk) begin
		if (rst) begin
			clearing <= 1'b1;
			clr_addr <= {ADDR_LEN{1'b0}};
		end else if (clearing) begin
			if (clr_addr == DEPTH - 1)
				clearing <= 1'b0;
			else
				clr_addr <= clr_addr + 1'b1;
		end
	end
	
	//canal de escrita (a limpeza tem prioridade)
	always @(posedge wr_clk) begin 
		if (clearing)
			buffer[clr_addr] <= {COLOR_DEPTH{1'b0}};
		else if (wr_enable)
			buffer[wr_addr] <= wr_data;
	end
	
	//canal de leitura
	always @(posedge rd_clk) begin
		rd_data <= buffer[rd_addr];
	end
	
	
endmodule 