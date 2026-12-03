module counter_tb;
    timeunit 10ns/1ps;
    localparam WIDTH = 8;
    logic rst,incr,clk=0;
    logic [WIDTH-1:0] count_reg;

    counter #(.N(WIDTH)) dut (.*);

    localparam CLOCK_PERIOD = 10;
    initial forever begin
        #(CLOCK_PERIOD/2) clk <= ~clk;
    end

    initial begin
    $dumpfile("waveform.vcd"); $dumpvars(0, dut);
    // Run simulation for 100 clock cycles

    #(CLOCK_PERIOD*2)
    @(posedge clk);
    #1 rst <= 1;

    repeat(2) @(posedge clk);
    #1 incr <= 1;

    repeat(2) @(posedge clk);
    #1 rst <= 0;

    repeat(5) @(posedge clk);
    #1 incr <= 0;

    #1 assert(count_reg == 5) $display("Counter test passed");
    else $error("Counter test failed: count_reg = %d", count_reg);

    @(posedge clk);
    #1 rst <= 1;

    #1 assert(count_reg == 0) $display("Counter reset test passed");
    else $error("Counter reset test failed: count_reg = %d", count_reg);

    @(posedge clk);
    $finish;
end
endmodule
