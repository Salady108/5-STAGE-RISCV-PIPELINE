`timescale 1ns / 1ps  // 1. Added timescale

module tb_riscv_sc;
    // cpu testbench

    reg clk;
    reg start;

    // 3. Used named port mapping (much safer!)
     PipelineCPU riscv_DUT(
        .clk(clk), 
        .start(start) // Or .rst(start) depending on your CPU module's naming
    );

    // 2. Combined clock initialization and generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Main stimulus block
    initial begin
        start = 0;
        #10 start = 1;
        #3000 $finish;
    end
    integer i;
    // Monitoring and dumping block
    initial begin
        $monitor("x1: %h x2: %h x3: %h x4: %h x5: %h mem[112]: %h mem[116]: %h", 
                 riscv_DUT.m_Register.regs[1], 
                 riscv_DUT.m_Register.regs[2], 
                 riscv_DUT.m_Register.regs[3],
                 riscv_DUT.m_Register.regs[4],
                 riscv_DUT.m_Register.regs[5],
                 riscv_DUT.m_DataMemory.data_memory[112],
                 riscv_DUT.m_DataMemory.data_memory[116]);
                 
        $dumpfile("dmp.vcd");
        $dumpvars(0, tb_riscv_sc);
        for (i = 0; i < 32; i = i + 1) begin
            $dumpvars(0, riscv_DUT.m_Register.regs[i]);
        end
    end

endmodule