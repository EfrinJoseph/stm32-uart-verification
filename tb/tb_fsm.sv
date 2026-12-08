module tb_fsm;
    import fsm_pkg::*;

    logic clk = 0, reset = 0;
    logic set_mode_run = 0, set_mode_pause = 0, set_mode_stop = 0;
    logic trigger_fault = 0, clear_fault = 0;
    state_t state;
    int errors = 0;

    fsm dut (.*);
    always #5 clk = ~clk;

    initial begin
        // ---- Test 1: REQ-S1, asynchronous reset to IDLE ----
        reset = 1;
        #3;                                   // before the first posedge
        if (state !== IDLE) begin
            $error("REQ-S1 during reset: expected IDLE, got %b", state);
            errors++;
        end
        reset = 0;
        @(negedge clk);
        if (state !== IDLE) begin
            $error("REQ-S1 after release: expected IDLE, got %b", state);
            errors++;
        end

        // ---- Test 2: REQ-S2, IDLE -> RUNNING on SET_MODE RUN ----
        reset = 1;                            // own start state, independent of test 1
        @(negedge clk);
        reset = 0;
        @(negedge clk);                       // now in IDLE, at a negedge

        set_mode_run = 1;                     // one-cycle pulse
        @(negedge clk);
        if (state !== RUNNING) begin
            $error("REQ-S2 IDLE->RUNNING: expected RUNNING, got %b", state);
            errors++;
        end
        set_mode_run = 0;
        @(negedge clk);
        if (state !== RUNNING) begin
            $error("REQ-S2 IDLE->RUNNING: expected to stay RUNNING after pulse, got %b", state);
            errors++;
        end

        // ---- Summary ----
        if (errors == 0) $display("PASS: all FSM tests");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
