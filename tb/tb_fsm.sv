module tb_fsm;
    import fsm_pkg::*;

    logic clk = 0, reset = 0;
    logic set_mode_run = 0, set_mode_pause = 0, set_mode_stop = 0;
    logic trigger_fault = 0, clear_fault = 0;
    state_t state;
    int errors = 0;                       // error counter, starts at 0

    fsm dut (.*);
    always #5 clk = ~clk;

    initial begin
        // REQ-S1: asynchronous reset to IDLE
        reset = 1;
        #3;                               // before the first posedge (5 ns)
        if (state !== IDLE) begin
            $error("REQ-S1 check 1: state not IDLE while reset high");
            errors++;
        end

        reset = 0;
        @(negedge clk);                   // one cycle later
        if (state !== IDLE) begin
            $error("REQ-S1 check 2: state left IDLE after reset release");
            errors++;
        end

        if (errors == 0) $display("PASS: REQ-S1");
        else             $display("FAIL: REQ-S1 (%0d errors)", errors);
        $finish;
    end
endmodule
