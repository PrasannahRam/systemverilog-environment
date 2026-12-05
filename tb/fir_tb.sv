module fir_tb;

    timeunit 1ns/1ps;
    localparam X_W=8,K_W=3,N=3;
    localparam Y_W = X_W + K_W + $clog2(N+1);

    localparam logic signed [K_W-1:0] K [N+1] = '{-2,-1,0,1} ;

    logic clk,rstn;
    localparam CLOCK_PERIOD = 10;
    initial forever begin
       #(CLOCK_PERIOD/2)
        clk = ~clk;
    end

    logic signed [X_W-1:0] x=0;
    logic signed [Y_W-1:0] y;

    fir #(.N(N), .X_W(X_W), .K_W(K_W), .K(K)) dut (.*);

    logic signed [X_W-1:0] zi [N+1] = '{default:0};
    logic signed [X_W-1:0] zq [$] = zi;                     //dynamic list
    
    int status, y_exp=0;
    int file_x = $fopen("data/fir/x.txt", "r");
    int file_y = $fopen("data/fir/y.txt", "w");

    // Drive signals
    initial begin
        $dumpfile("waveform.vcd"); $dumpvars(0, fir_tb);

        #10 rstn <= 1;

        while (!$feof(file_x))
        @(posedge clk) #1 status = $fscanf(file_x, "%d\r", x);
        $fclose(file_x);

        $fclose(file_y);
        $finish();
    end

    // Monitor signals
    initial forever begin
        @(posedge clk) #2
        zq.push_front(x);
        zq.pop_back();

        y_exp = 0;
        foreach (zq[i]) begin
                y_exp += int'(zq[i]) * int'(K[i]);
            end

        assert (y==y_exp) begin
        $display("OK: y:%d", y);
        $fdisplay(file_y, "%d", y);
        end else $display("Error: y:%d != y_exp:%d", y, y_exp);
    end
endmodule