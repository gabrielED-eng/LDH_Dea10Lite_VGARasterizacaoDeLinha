module line_raster #(
    parameter COLOR_DEPTH = 1,
    parameter WIDTH       = 640,
    parameter HEIGHT      = 480,

    parameter X_LEN = $clog2(WIDTH),
    parameter Y_LEN = $clog2(HEIGHT)
)(
    input                        clk,
    input                        rst,
    input                        enable,
    input      [9:0]             x0,
    input      [9:0]             y0,
    input      [9:0]             x1,
    input      [9:0]             y1,
    output reg                   wr_enable,
    output     [COLOR_DEPTH-1:0] color,
    output reg [X_LEN-1:0]       x,
    output reg [Y_LEN-1:0]       y
);

	assign color = {COLOR_DEPTH{1'b1}};

   localparam S_IDLE = 1'b0;
   localparam S_DRAW = 1'b1;

   reg state;


   reg signed [12:0] cx, cy;
   reg signed [12:0] ex, ey;    
   reg signed [12:0] dx, dy;
   reg signed [12:0] sx, sy;
   reg signed [12:0] err;
   reg signed [12:0] e2;


	always @(posedge clk) begin
		if (rst) begin
			state     <= S_IDLE;
			wr_enable <= 1'b0;
			x         <= {X_LEN{1'b0}};
			y         <= {Y_LEN{1'b0}};
			cx  <= 13'sd0; cy  <= 13'sd0;
			ex  <= 13'sd0; ey  <= 13'sd0;
			dx  <= 13'sd0; dy  <= 13'sd0;
			sx  <= 13'sd0; sy  <= 13'sd0;
			err <= 13'sd0;
      end else begin
			wr_enable <= 1'b0;

			case (state)
            S_IDLE: begin
					if (enable) begin
						cx <= {3'b000, x0};
						cy <= {3'b000, y0};
						ex <= {3'b000, x1};
						ey <= {3'b000, y1};

						dx <=  ({3'b000, x1} >= {3'b000, x0}) ? ({3'b000, x1} - {3'b000, x0}) : ({3'b000, x0} - {3'b000, x1});
						dy <=  ({3'b000, y1} >= {3'b000, y0}) ? ({3'b000, y0} - {3'b000, y1}) : ({3'b000, y1} - {3'b000, y0});


						sx <= ({3'b000, x0} < {3'b000, x1}) ? 13'sd1 : -13'sd1;
						sy <= ({3'b000, y0} < {3'b000, y1}) ? 13'sd1 : -13'sd1;
						err <= ({3'b000, x1} >= {3'b000, x0}) ? ({3'b000, x1} - {3'b000, x0}) : ({3'b000, x0} - {3'b000, x1}) + 
								 ({3'b000, y1} >= {3'b000, y0}) ? ({3'b000, y0} - {3'b000, y1}) : ({3'b000, y1} - {3'b000, y0});
						state <= S_DRAW;
					end
            end

            S_DRAW: begin
					wr_enable <= 1'b1;
					x         <= cx[X_LEN-1:0];
					y         <= cy[Y_LEN-1:0];
	
					e2 = err <<< 1;
	
					if ((e2 >= dy))cx <= cx + sx;
					if ((e2 <= dx))cy <= cy + sy;
					err <= err + ((e2 >= dy)? dy : 13'sd0) + ((e2 <= dx) ? dx : 13'sd0);
					
					if (((e2 >= dy) && (cx == ex)) || ((e2 <= dx) && (cy == ey)))
						state <= S_IDLE;
				end
			endcase
		end
	end

endmodule 