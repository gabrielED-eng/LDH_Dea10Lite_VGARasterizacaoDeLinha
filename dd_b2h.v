module dd_b2h (
    input  wire [9:0] value,   
    output wire [7:0] HEX0,      
    output wire [7:0] HEX1,    
    output wire [7:0] HEX2,    
    output wire [7:0] HEX3    
);

   
    reg [15:0] bcd; 
    integer i;

    always @* begin
        bcd = 16'd0;
        for (i = 9; i >= 0; i = i - 1) begin
            
            if (bcd[3:0]   >= 5) bcd[3:0]   = bcd[3:0]   + 4'd3;
            if (bcd[7:4]   >= 5) bcd[7:4]   = bcd[7:4]   + 4'd3;
            if (bcd[11:8]  >= 5) bcd[11:8]  = bcd[11:8]  + 4'd3;
            if (bcd[15:12] >= 5) bcd[15:12] = bcd[15:12] + 4'd3;
            bcd = {bcd[14:0], value[i]};
        end
    end

	bin7seg h1(.bin(bcd[3:0]), .hex(HEX0));
	bin7seg h2(.bin(bcd[7:4]), .hex(HEX1));
	bin7seg h3(.bin(bcd[11:8]), .hex(HEX2));
	bin7seg h4(.bin(bcd[15:12]), .hex(HEX3));

endmodule 