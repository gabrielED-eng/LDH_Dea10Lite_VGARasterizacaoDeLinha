module clk_25M(
	input clk_50M,
	input reset,
	output reg clk_out
);

	reg count;

	always @(posedge clk_50M) begin
		if (reset) begin
			clk_out <= 0;
		end else begin
			clk_out <= ~clk_out;
		end
	end

endmodule