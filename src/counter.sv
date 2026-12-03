module counter #(
    parameter N = 8
) (
    input logic rst,incr,clk,
    output logic [N-1:0] count_reg
);

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        count_reg <= 0;
    end else if (incr) begin
        count_reg <= count_reg + 1;
    end
    end
endmodule


//<= non blocking assignment for always_ff
// = blocking assignment for always_comb
