module vga_controller
#(
    parameter WIDTH  = 640,
    parameter HEIGHT = 480,
    parameter COLOR_DEPTH = 1,

    // temporização horizontal
    parameter H_FP   = 16,
    parameter H_SYNC = 96,
    parameter H_BP   = 48,

    // temporização horizontal
    parameter V_FP   = 10,
    parameter V_SYNC = 2,
    parameter V_BP   = 33,

    // calculado em tempo de compilação
    parameter H_TOTAL = WIDTH  + H_FP + H_SYNC + H_BP,   // 800
    parameter V_TOTAL = HEIGHT + V_FP + V_SYNC + V_BP,   // 525
    parameter X_LEN = $clog2(WIDTH),
    parameter Y_LEN = $clog2(HEIGHT)
)(
    input pixel_clk,
    input rst,

    input [COLOR_DEPTH-1:0] pixel_data,

    output [X_LEN-1:0] x,
    output [Y_LEN-1:0] y,

    output [3:0] r,
    output [3:0] g,
    output [3:0] b,
    output h_sync,
    output v_sync
);

    reg [$clog2(H_TOTAL)-1:0] h_counter;
    reg [$clog2(V_TOTAL)-1:0] v_counter;

    always @(posedge pixel_clk or posedge rst) begin
        if (rst) begin
            h_counter <= 0;
            v_counter <= 0;
        end else if (h_counter == H_TOTAL - 1) begin
            h_counter <= 0;
            if (v_counter == V_TOTAL - 1)
                v_counter <= 0;
            else
                v_counter <= v_counter + 1'b1;
        end else begin
            h_counter <= h_counter + 1'b1;
        end
    end

    assign h_sync = ~((h_counter >= WIDTH + H_FP) &&
                      (h_counter <  WIDTH + H_FP + H_SYNC));
    assign v_sync = ~((v_counter >= HEIGHT + V_FP) &&
                      (v_counter <  HEIGHT + V_FP + V_SYNC));

    wire video_on = (h_counter < WIDTH) && (v_counter < HEIGHT);

    assign x = video_on ? h_counter[X_LEN-1:0] : {X_LEN{1'b0}};
    assign y = video_on ? v_counter[Y_LEN-1:0] : {Y_LEN{1'b0}};

  
    assign r = {4{video_on && pixel_data[0]}};
    assign g = {4{video_on && pixel_data[0]}};
    assign b = {4{video_on && pixel_data[0]}};

endmodule