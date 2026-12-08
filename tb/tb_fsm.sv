module tb_fsm;
    import fsm_pkg::*;

    logic clk = 0, reset = 0;
    logic set_mode_run = 0, set_mode_pause = 0, set_mode_stop = 0;
    logic trigger_fault = 0, clear_fault = 0;
    state_t state;
    int errors = 0;

    fsm dut (.*);
    always #5 clk = ~clk;

    // ---------- Tasks: declared ONCE, at module level ----------
    task do_reset();
        reset = 1;
        @(negedge clk);
        reset = 0;
        @(negedge clk);                       // ends in IDLE, at a negedge
    endtask

    task check_state(input state_t expected, input string label);
        if (state !== expected) begin
            $error("%s: expected %b, got %b", label, expected, state);
            errors++;
        end
    endtask

    // ---------- Tests: tasks are CALLED here ----------
    initial begin
        // Test 1: REQ-S1, asynchronous reset to IDLE
        reset = 1;
        #3;                                   // before the first posedge
        check_state(IDLE, "REQ-S1 during reset");
        reset = 0;
        @(negedge clk);
        check_state(IDLE, "REQ-S1 after release");

        // Test 2: REQ-S2, IDLE -> RUNNING on SET_MODE RUN
        do_reset();
        set_mode_run = 1;
        @(negedge clk);
        check_state(RUNNING, "REQ-S2 IDLE->RUNNING");
        set_mode_run = 0;
        @(negedge clk);
        check_state(RUNNING, "REQ-S2 IDLE->RUNNING, stays after pulse");

        // Summary
        if (errors == 0) $display("PASS: all FSM tests");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
