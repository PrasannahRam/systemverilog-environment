module fir2 #(
    parameter N = 5,X_W = 8,K_W = 3,
    parameter logic signed [K_W-1:0] K [N+1] = '{-3,-2,-1,0,1,2},
    localparam Y_W = X_W + K_W + $clog2(N+1)
) (
    input logic signed [X_W-1:0] x,
    input logic clk,rstn,
    output logic signed [Y_W-1:0] y
);
    
    logic signed [X_W+K_W-1:0] zi [N+1]= '{default:0};

    always_comb begin
        foreach (zi[i]) begin
            zi[i] = x * K[N-i];
        end
    end

    logic signed [Y_W-1:0] ffi [N+1]= '{default:0};
    logic signed [Y_W-1:0] ffo [N]= '{default:0};
    
   always_ff @(posedge clk or negedge rstn) begin
    if (!rstn)
        foreach (ffo[i]) ffo[i] <= '0;
    else
        foreach (ffo[i]) ffo[i] <= ffi[i];
    end


    always_comb begin
        ffi[0] = zi[0];

        for (int i = 1;i<N+1 ;i++ ) begin
            ffi[i] = Y_W'(zi[i]) + ffo[i-1];
        end
    end

    assign y = ffi[N];
    


endmodule
