`timescale 1ns/1ps

module test_bench;                          // FIX: đổi từ cpu_tb → test_bench
    // ── DUT signals ──
    logic clk;
    logic rst_n;

    // ── Instantiate DUT ──
    cpu DUT(.clk(clk), .rst_n(rst_n));

    // ── Clock: 10ns period ──
    initial clk = 0;
    always #5 clk = ~clk;

    // ── Task: reset ──
    task do_reset;
        rst_n = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst_n = 1;
        @(posedge clk); #1;
    endtask

    // ── Task: run N cycles ──
    task run_cycles(input int n);
        repeat(n) @(posedge clk);
        #1;
    endtask

    // ── Helper: read register ──
    function automatic [31:0] read_reg(input [4:0] idx);
        return DUT.REGFILE.regs[idx];
    endfunction

    // ── Helper: read dmem word ──
    function automatic [31:0] read_dmem(input [11:0] word_idx);
        return DUT.dmem[word_idx];
    endfunction

    // ── PASS/FAIL counter ──
    int pass_cnt = 0, fail_cnt = 0;
    task check(input string name, input [31:0] got, input [31:0] exp);
        if (got === exp) begin
            $display("  PASS  %-20s  got=0x%08h", name, got);
            pass_cnt++;
        end else begin
            $display("  FAIL  %-20s  got=0x%08h  exp=0x%08h", name, got, exp);
            fail_cnt++;
        end
    endtask

    // ════════════════════════════════════
    // TEST 1: R-type & I-type
    // ════════════════════════════════════
    task test_rtype;
        $display("\n=== TEST 1: R-type & I-type ===");
        // FIX: dùng hierarchical path đúng với imem của bạn
        $readmemh("test_rtype.hex", DUT.imem);
        do_reset();
        run_cycles(10);
        check("x1 = 5",  read_reg(1),  32'd5);
        check("x2 = 3",  read_reg(2),  32'd3);
        check("x3 = 8",  read_reg(3),  32'd8);
        check("x4 = 2",  read_reg(4),  32'd2);
        check("x5 = 1",  read_reg(5),  32'd1);
        check("x6 = 7",  read_reg(6),  32'd7);
    endtask

    // ════════════════════════════════════
    // TEST 2: Load / Store
    // ════════════════════════════════════
    task test_load_store;
        $display("\n=== TEST 2: Load / Store ===");
        $readmemh("test_ls.hex", DUT.imem);
        do_reset();
        run_cycles(8);
        check("dmem[0]=42", read_dmem(0), 32'd42);
        check("x2=42",      read_reg(2),  32'd42);
    endtask

    // ════════════════════════════════════
    // TEST 3: Branch BEQ taken
    // ════════════════════════════════════
    task test_branch;
        $display("\n=== TEST 3: Branch BEQ ===");
        $readmemh("test_branch.hex", DUT.imem);
        do_reset();
        run_cycles(10);
        check("x3=1 (branch taken)", read_reg(3), 32'd1);
        check("x1=5", read_reg(1), 32'd5);
        check("x2=5", read_reg(2), 32'd5);
    endtask

    // ════════════════════════════════════
    // TEST 4: x0 hardwired = 0
    // ════════════════════════════════════
    task test_x0;
        $display("\n=== TEST 4: x0 hardwired ===");
        $readmemh("test_x0.hex", DUT.imem);
        do_reset();
        run_cycles(5);
        check("x0 = 0", read_reg(0), 32'd0);
    endtask

    // ════════════════════════════════════
    // TEST 5: PC reset về 0
    // ════════════════════════════════════
    task test_reset;
        $display("\n=== TEST 5: PC reset ===");
        $readmemh("test_rtype.hex", DUT.imem);
        do_reset();
        run_cycles(3);
        rst_n = 0;
        @(posedge clk); #1;
        check("PC=0 after rst", DUT.pc, 32'h0);
        rst_n = 1;
        @(posedge clk); #1;
    endtask

    // ════════════════════════════════════
    // MAIN
    // ════════════════════════════════════
    initial begin
        $dumpfile("cpu_tb.vcd");
        $dumpvars(0, test_bench);           // FIX: đổi từ cpu_tb → test_bench

        rst_n = 0;

        test_rtype();
        test_load_store();
        test_branch();
        test_x0();
        test_reset();

        $display("\n=============================");
        $display("  PASSED: %0d", pass_cnt);
        $display("  FAILED: %0d", fail_cnt);
        $display("=============================\n");

        if (fail_cnt == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $finish;
    end

    // Timeout watchdog
    initial begin
        #50000;
        $display("TIMEOUT — simulation qua lau");
        $finish;
    end

endmodule
