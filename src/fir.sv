module fir #(
    parameter int N = 5,
    parameter int X_W = 8,
    parameter int K_W = 4,
    parameter logic [X_W-1:0] K [N+1] = {1,2,3,4,5,6}, 
    localparam int W_Y = X_W + K_W + $clog2(N+1)
) (
    input  logic clk,
    input  logic rstn,
    input  logic signed [X_W-1:0] x,
    output logic signed [W_Y-1:0] y
);
    logic signed [N:0][X_W-1:0] z;

    assign z[0] = x;

    always_ff @(posedge clk or negedge rstn) begin
        if (!rstn)
            z[N:1] <= '0;
        else
            z[N:1] <= z[N-1:0];
    end

    always_comb begin
        y = '0;
        for (int i = 0; i <= N; i++) begin
            y += z[i] * $signed(K[i]);
        end
    end

endmodule