module control_unit(
    // Generic control signals
    input clk,
    input rst,
    output reg [2:0] state,

    // Inputs from Instruction Decoder
    input [3:0] opcode,
    input [2:0] rd, 
    input [2:0] rs1, 
    input [2:0] rs2,
    input [7:0] imm_val, 
    input [7:0] addr,
    input [2:0] cond,
    
    // Interface to/from ALU
    output reg [3:0] alu_oper,      // 4-bit ALU operation to match updated alu.v
    output reg [7:0] alu_oper_a, 
    output reg [7:0] alu_oper_b,
    input [7:0] alu_result,
    input alu_carry,                // Added to update Status Register
    input alu_borrow,               // Added to update Status Register

    // Interface to/from Register File
    output reg reg_we,
    output reg [2:0] reg_rd_addr1, 
    output reg [2:0] reg_rd_addr2,
    output reg [2:0] reg_wr_addr,
    output reg [7:0] reg_wr_data,
    input [7:0] reg_rd_data1, 
    input [7:0] reg_rd_data2,

    // Interface to/from Data Memory (RAM)
    output reg mem_we,
    output reg [7:0] mem_addr, 
    output reg [7:0] mem_din,
    input [7:0] mem_dout,           // Added missing comma in port list

    // Interface to/from Program Counter (PC)
    output reg [7:0] pc_din,
    output reg pc_we,
    input [7:0] pc_dout
);

    // State parameters
    parameter FETCH     = 3'b000;
    parameter DECODE    = 3'b001;
    parameter EXECUTE   = 3'b010;
    parameter MEMORY    = 3'b011;
    parameter WRITEBACK = 3'b100;

    reg [2:0] current_state, next_state;
    reg [7:0] status; // Status Register: bit0=Z, bit1=C, bit2=B

    // 1. Sequential State and Status Register Update
    always @(posedge clk) begin
        if (rst) begin
            current_state <= FETCH;
            status        <= 8'h00;
        end else begin
            current_state <= next_state;
            
            // Update Status Register at the end of execution for ALU operations
            if (current_state == WRITEBACK && (opcode >= 4'b0001 && opcode <= 4'b0101)) begin
                status[0] <= (alu_result == 8'h00); // Zero flag
                if (opcode == 4'b0001) // ADD
                    status[1] <= alu_carry;
                if (opcode == 4'b0010) // SUB
                    status[2] <= alu_borrow;
            end
        end
    end

    // 2. Branch Condition Evaluation
    reg branch_taken;
    always @(*) begin
        case (cond)
            3'b000:  branch_taken = status[0];  // BZ (Branch if Zero)
            3'b001:  branch_taken = ~status[0]; // BNZ (Branch if Not Zero)
            3'b010:  branch_taken = status[1];  // BC (Branch if Carry)
            3'b011:  branch_taken = status[2];  // BB (Branch if Borrow)
            default: branch_taken = 1'b0;
        endcase
    end

    // 3. Next State and Output Control Logic (Combinational)
    always @(*) begin
        // --- Default assignments to prevent latches ---
        next_state   = current_state;
        state        = current_state;
        
        alu_oper     = opcode;      // Pass 4-bit opcode directly to ALU
        alu_oper_a   = reg_rd_data1;
        alu_oper_b   = reg_rd_data2;
        
        reg_we       = 1'b0;
        reg_rd_addr1 = rs1;
        reg_rd_addr2 = rs2;
        reg_wr_addr  = rd;
        reg_wr_data  = 8'h00;
        
        mem_we       = 1'b0;
        mem_addr     = 8'h00;
        mem_din      = 8'h00;
        
        pc_din       = 8'h00;
        pc_we        = 1'b0;

        case (current_state)
            
            // --- FETCH: Fetch instruction and increment PC ---
            FETCH: begin
                next_state = DECODE;
                pc_din     = pc_dout + 8'd1; // Default PC increment
                pc_we      = 1'b1;           // Write enable asserted to step PC
            end

            // --- DECODE: Read source operands (asynchronous) ---
            DECODE: begin
                next_state = EXECUTE;
            end

            // --- EXECUTE: Compute ALU results or evaluate control flow ---
            EXECUTE: begin
                case (opcode)
                    4'b0000: begin // NOP
                        next_state = FETCH;
                    end
                    
                    4'b0001, 4'b0010, 4'b0011, 4'b0100, 4'b0101: begin // ALU Ops (ADD, SUB, AND, OR, XOR)
                        next_state = WRITEBACK;
                        alu_oper_a = reg_rd_data1;
                        alu_oper_b = reg_rd_data2;
                    end
                    
                    4'b0110: begin // MOV (Bypasses ALU)
                        next_state = WRITEBACK;
                    end
                    
                    4'b0111: begin // LDI (Bypasses ALU)
                        next_state = WRITEBACK;
                    end
                    
                    4'b1000: begin // LD (Direct Load)
                        next_state = MEMORY;
                        mem_addr   = addr;
                    end
                    
                    4'b1001: begin // ST (Direct Store)
                        next_state = MEMORY;
                        mem_addr   = addr;
                        reg_rd_addr1 = rd;       // Read the source register to write (stored in Rd field)
                        mem_din    = reg_rd_data1;
                    end
                    
                    4'b1010: begin // LDR (Indirect Load)
                        next_state = MEMORY;
                        reg_rd_addr1 = rs1;      // Rs1 holds the base memory address
                        mem_addr   = reg_rd_data1;
                    end
                    
                    4'b1011: begin // STR (Indirect Store)
                        next_state = MEMORY;
                        reg_rd_addr1 = rs1;      // Rs1 holds the base memory address
                        reg_rd_addr2 = rd;       // Rd holds the source register to write
                        mem_addr   = reg_rd_data1;
                        mem_din    = reg_rd_data2;
                    end
                    
                    4'b1100: begin // JMP (Unconditional Jump)
                        next_state = FETCH;
                        pc_din     = addr;       // Overwrites the incremented PC
                        pc_we      = 1'b1;
                    end
                    
                    4'b1101: begin // BR (Conditional Branch)
                        next_state = FETCH;
                        if (branch_taken) begin
                            pc_din = addr;       // Overwrites the incremented PC
                            pc_we  = 1'b1;
                        end
                    end
                    
                    default: begin
                        next_state = FETCH;
                    end
                endcase
            end

            // --- MEMORY: Access RAM (read or write) ---
            MEMORY: begin
                // Maintain memory address and write data signals to keep them stable
                case (opcode)
                    4'b1000: begin // LD
                        next_state = WRITEBACK;
                        mem_addr   = addr;
                    end
                    4'b1001: begin // ST
                        next_state = FETCH;
                        mem_we     = 1'b1;
                        mem_addr   = addr;
                        reg_rd_addr1 = rd;
                        mem_din    = reg_rd_data1;
                    end
                    4'b1010: begin // LDR
                        next_state = WRITEBACK;
                        reg_rd_addr1 = rs1;
                        mem_addr   = reg_rd_data1;
                    end
                    4'b1011: begin // STR
                        next_state = FETCH;
                        mem_we     = 1'b1;
                        reg_rd_addr1 = rs1;
                        reg_rd_addr2 = rd;
                        mem_addr   = reg_rd_data1;
                        mem_din    = reg_rd_data2;
                    end
                    default: begin
                        next_state = FETCH;
                    end
                endcase
            end

            // --- WRITEBACK: Write results back to GPRs ---
            WRITEBACK: begin
                next_state  = FETCH;
                reg_we      = 1'b1;
                reg_wr_addr = rd;
                
                case (opcode)
                    4'b0001, 4'b0010, 4'b0011, 4'b0100, 4'b0101: begin
                        reg_wr_data = alu_result;       // Write ALU result
                    end
                    4'b0110: begin
                        reg_wr_data = reg_rd_data1;     // MOV (Write register Rs1)
                    end
                    4'b0111: begin
                        reg_wr_data = imm_val;          // LDI (Write 8-bit immediate)
                    end
                    4'b1000: begin
                        reg_wr_data = mem_dout;         // LD (Write RAM data)
                        mem_addr    = addr;             // Keep memory address stable during WRITEBACK
                    end
                    4'b1010: begin
                        reg_wr_data = mem_dout;         // LDR (Write RAM data)
                        reg_rd_addr1 = rs1;
                        mem_addr    = reg_rd_data1;     // Keep memory address stable during WRITEBACK
                    end
                    default: begin
                        reg_we = 1'b0;
                    end
                endcase
            end

            default: begin
                next_state = FETCH;
            end
        endcase
    end

endmodule