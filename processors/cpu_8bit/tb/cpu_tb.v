// `define VERBOSE_TRACE 
module cpu_tb;
    reg clk;
    reg rst;

    // Memory interface wires connecting CPU to ROM and RAM
    wire [7:0] instr_addr;
    wire [15:0] instruction;
    wire mem_we;
    wire [7:0] mem_addr;
    wire [7:0] mem_din;
    wire [7:0] mem_dout;
    wire [7:0] ram_data_mon = mem_we ? mem_din : mem_dout; // Intermediate net for $monitor

    // 1. Instantiate the CPU (Design Under Test)
    cpu dut (
        .clk(clk),
        .rst(rst),
        .instr_addr(instr_addr),
        .instruction(instruction),
        .mem_we(mem_we),
        .mem_addr(mem_addr),
        .mem_din(mem_din),
        .mem_dout(mem_dout)
    );

    // 2. Instantiate the Instruction Memory (ROM)
    instruction_memory rom (
        .addr(instr_addr),
        .instruction(instruction)
    );

    // 3. Instantiate the Data Memory (RAM)
    data_memory ram (
        .clk(clk),
        .we(mem_we),
        .addr(mem_addr),
        .din(mem_din),
        .dout(mem_dout)
    );

    // 4. Clock Generator (10 time units period -> 100MHz if 1ns unit)
    always #5 clk = ~clk;

    // 5. Test Sequence
    initial begin
        // Waveform dumping for GTKWave or other viewers
        $dumpfile("cpu_tb.vcd");
        $dumpvars(0, cpu_tb);

        // Initialize signals
        clk = 0;
        rst = 1;      // Assert active-high reset
        #15;          // Hold reset for 1.5 clock cycles
        
        rst = 0;      // Deassert reset to start CPU execution
        
        // Watchdog timeout to prevent infinite simulation run in case of CPU hang
        #1000;
        $display("Simulation Timeout! Watchdog expired.");
        print_summary;
        $finish;
    end

    // 7. Dynamic End-of-Test (EOT) Detection (Self-terminating)
    always @(posedge clk) begin
        // If we are in EXECUTE state (3'b010) and executing JMP (4'b1100) to self:
        if (dut.state == 3'b010 && dut.ir[15:12] == 4'b1100) begin
            if (dut.ir[7:0] == (dut.pc_out - 1)) begin
                $display("------------------------------------------------------------------------------------------------------------------------");
                $display("Halt loop (JMP to self) detected at Address %d. Terminating simulation dynamically!", dut.ir[7:0]);
                print_summary;
                $finish;
            end
        end
    end

    // Helper task to print a human-readable end-of-test execution report
    task print_summary;
        begin
            $display("\n==================================================");
            $display("               CPU SIMULATION SUMMARY              ");
            $display("==================================================");
            $display(" Registers:");
            $display("   R0: %d (0x%h)    R4: %d (0x%h)", dut.reg_file.registers[0], dut.reg_file.registers[0], dut.reg_file.registers[4], dut.reg_file.registers[4]);
            $display("   R1: %d (0x%h)    R5: %d (0x%h)", dut.reg_file.registers[1], dut.reg_file.registers[1], dut.reg_file.registers[5], dut.reg_file.registers[5]);
            $display("   R2: %d (0x%h)    R6: %d (0x%h)", dut.reg_file.registers[2], dut.reg_file.registers[2], dut.reg_file.registers[6], dut.reg_file.registers[6]);
            $display("   R3: %d (0x%h)    R7: %d (0x%h)", dut.reg_file.registers[3], dut.reg_file.registers[3], dut.reg_file.registers[7], dut.reg_file.registers[7]);
            $display("--------------------------------------------------");
            if (dut.reg_file.registers[4] == 8'hFF)
                $display(" RESULT: R1 and R2 were EQUAL (R4 = 0xFF) [SUCCESS]");
            else if (dut.reg_file.registers[4] == 8'h00)
                $display(" RESULT: R1 and R2 were NOT EQUAL (R4 = 0x00) [NOT EQUAL]");
            else
                $display(" RESULT: Unknown (R4 = 0x%h)", dut.reg_file.registers[4]);
            $display("==================================================\n");
        end
    endtask

    // 6. Cycle-by-Cycle CPU Signals Monitor
    `ifdef VERBOSE_TRACE
    always @(posedge clk) begin
        $display("%8t | posedge clk | rst=%b state=%3b pc_out=%h ir=%h inst=%h | reg_we=%b wr_addr=%d wr_data=%h rd_data1=%h rd_data2=%h | alu_op=%b oper_a=%h oper_b=%h alu_res=%h | mem_we=%b mem_addr=%h mem_din=%h mem_dout=%h",
                 $time, rst, dut.state, dut.pc_out, dut.ir, instruction, 
                 dut.reg_we, dut.reg_wr_addr, dut.reg_wr_data, dut.reg_rd_data1, dut.reg_rd_data2,
                 dut.alu_oper, dut.alu_oper_a, dut.alu_oper_b, dut.alu_result,
                 mem_we, mem_addr, mem_din, mem_dout);
        $fflush;
    end

    always @(negedge clk) begin
        $display("%8t | negedge clk | rst=%b state=%3b pc_out=%h ir=%h inst=%h | reg_we=%b wr_addr=%d wr_data=%h rd_data1=%h rd_data2=%h | alu_op=%b oper_a=%h oper_b=%h alu_res=%h | mem_we=%b mem_addr=%h mem_din=%h mem_dout=%h",
                 $time, rst, dut.state, dut.pc_out, dut.ir, instruction, 
                 dut.reg_we, dut.reg_wr_addr, dut.reg_wr_data, dut.reg_rd_data1, dut.reg_rd_data2,
                 dut.alu_oper, dut.alu_oper_a, dut.alu_oper_b, dut.alu_result,
                 mem_we, mem_addr, mem_din, mem_dout);
        $fflush;
    end
    `endif

endmodule
