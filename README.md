# RTL Repository

This repository contains Verilog RTL designs organized into logical directories representing different digital design categories—ranging from basic building blocks to combinational/sequential logic, finite state machines (FSMs), and processor designs.

## Repository Structure

```text
RTL/
├── basics/               # Basic syntax, signals, and simple components
│   ├── blink/            # Simple LED blinker
│   ├── delays/           # Examples demonstrating gate/wire delays
│   ├── dff/              # D Flip-Flop designs
│   ├── hello_world/      # Hello World simulation testbench
│   └── signal_change/    # Signal value monitoring and tracking
│
├── combinational/        # Combinational logic circuits
│   ├── half_adder/       # Half adder logic
│   ├── full_adder/       # Full adder base implementation
│   ├── full_adder1/      # Full adder variation 1
│   └── full_adder2/      # Full adder variation 2
│
├── sequential/           # Sequential logic circuits and registers
│   ├── clock_gen/        # Clock generator modules
│   ├── countBY2/         # Counter incrementing by 2
│   ├── counter/          # 4-bit free-running counter
│   ├── counter2/         # 32-bit free-running counter with reset
│   ├── counter_with_reset/ # Counter with synchronous/asynchronous reset
│   ├── enable/           # Counter with enable signal
│   ├── paralleLoad/      # Register with parallel load capability
│   ├── ring/             # Ring counter design
│   ├── Serial_inp/       # Shift register with serial inputs
│   ├── shiftReg/         # Basic shift register
│   └── universal_reg/    # Universal shift register
│
├── fsm/                  # Finite State Machines (FSM)
│   ├── detect/           # Simple 1011 sequence detector
│   ├── fsm_updown/       # Up-Down counter FSM
│   ├── seq_det/          # Overlapping sequence detector
│   ├── seq_det1/         # Non-overlapping sequence detector
│   ├── seq_det2/         # Sequence detector variant 2
│   ├── seq_det3/         # Sequence detector variant 3
│   ├── seq_det4/         # Sequence detector variant 4
│   ├── seq_det5/         # Sequence detector variant 5
│   └── traffic/          # Traffic light controller FSM
│
├── processors/           # Microprocessors and CPU architectures
│   └── cpu_8bit/         # An 8-bit CPU architecture design
│
├── docs/                 # Documentation and architecture diagrams
├── scripts/              # Compilation and simulation runner scripts
└── tools/                # Additional developer utility tools
```

## How to Simulate
Typically, modules can be simulated using a Verilog simulator like Icarus Verilog (`iverilog`):

1. **Compile**:
   ```bash
   iverilog -o design.out design.v design_tb.v
   ```
2. **Run**:
   ```bash
   vvp design.out
   ```
3. **View Waveforms (if VCD is generated)**:
   ```bash
   gtkwave design.vcd
   ```
