module fir #(
    parameter int N = 5,
    parameter int X_W = 8,
    parameter int K_W = 4,
    parameter logic [(N+1)*K_W-1:0] K = {
        4'sd6, 4'sd5, 4'sd4, 4'sd3, 4'sd2, 4'sd1
    },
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
            y += z[i] * $signed(K[i*K_W +: K_W]);
        end
    end

endmodule