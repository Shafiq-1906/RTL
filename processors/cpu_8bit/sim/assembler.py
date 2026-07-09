import sys
import os
import re

# ISA Definitions
OPCODES = {
    "NOP": 0x0,
    "ADD": 0x1,
    "SUB": 0x2,
    "AND": 0x3,
    "OR":  0x4,
    "XOR": 0x5,
    "MOV": 0x6,
    "LDI": 0x7,
    "LD":  0x8,
    "ST":  0x9,
    "LDR": 0xA,
    "STR": 0xB,
    "JMP": 0xC,
    "BR":  0xD
}

BRANCH_CONDS = {
    "BZ":  0,
    "BNZ": 1,
    "BC":  2,
    "BB":  3
}

def parse_number(val_str):
    """Parse a number string that can be decimal or hexadecimal."""
    val_str = val_str.strip()
    
    # Handle custom verilog format like 8'h20
    match = re.match(r"\d+'h([0-9a-fA-F]+)", val_str)
    if match:
        return int(match.group(1), 16)
        
    # Handle 0x20 format
    if val_str.lower().startswith("0x"):
        return int(val_str, 16)
        
    # Handle 20h format
    if val_str.lower().endswith("h"):
        return int(val_str[:-1], 16)
        
    # Standard decimal
    return int(val_str)

def parse_register(reg_str):
    """Parse register names like R0-R7."""
    reg_str = reg_str.strip().upper()
    if not reg_str.startswith("R") or not reg_str[1:].isdigit():
        raise ValueError(f"Invalid register name: {reg_str}")
    reg_num = int(reg_str[1:])
    if reg_num < 0 or reg_num > 7:
        raise ValueError(f"Register index out of bounds (R0-R7): {reg_str}")
    return reg_num

def assemble_line(line, line_num):
    # Remove comments
    line = re.sub(r"[;#].*$", "", line).strip()
    if not line:
        return None
        
    # Tokenize by split (ignoring commas)
    tokens = [t.strip() for t in line.replace(",", " ").split() if t.strip()]
    if not tokens:
        return None
        
    mnemonic = tokens[0].upper()
    if mnemonic not in OPCODES:
        raise ValueError(f"Line {line_num}: Unknown mnemonic '{mnemonic}'")
        
    opcode = OPCODES[mnemonic]
    instr = 0
    
    try:
        if mnemonic == "NOP":
            # 16'h0000
            instr = 0
            
        elif mnemonic in ["ADD", "SUB", "AND", "OR", "XOR"]:
            # R-type: Opcode[15:12], Rd[11:9], Rs1[8:6], Rs2[5:3], Unused[2:0]=0
            if len(tokens) < 4:
                raise ValueError(f"{mnemonic} requires Rd, Rs1, Rs2")
            rd = parse_register(tokens[1])
            rs1 = parse_register(tokens[2])
            rs2 = parse_register(tokens[3])
            instr = (opcode << 12) | (rd << 9) | (rs1 << 6) | (rs2 << 3)
            
        elif mnemonic == "MOV":
            # R-type: Opcode[15:12], Rd[11:9], Rs1[8:6], Rs2[5:3]=0, Unused[2:0]=0
            if len(tokens) < 3:
                raise ValueError("MOV requires Rd, Rs1")
            rd = parse_register(tokens[1])
            rs1 = parse_register(tokens[2])
            instr = (opcode << 12) | (rd << 9) | (rs1 << 6)
            
        elif mnemonic in ["LDI", "LD", "ST"]:
            # I-type: Opcode[15:12], Rd/Rs[11:9], U[8]=0, Imm8[7:0]
            if len(tokens) < 3:
                raise ValueError(f"{mnemonic} requires register and immediate/address")
            reg = parse_register(tokens[1])
            imm = parse_number(tokens[2])
            if imm < 0 or imm > 255:
                raise ValueError(f"Immediate value {imm} out of 8-bit bounds (0-255)")
            instr = (opcode << 12) | (reg << 9) | imm
            
        elif mnemonic in ["LDR", "STR"]:
            # M-type: Opcode[15:12], Rd/Rs[11:9], Rs1[8:6], Unused[5:0]=0
            if len(tokens) < 3:
                raise ValueError(f"{mnemonic} requires reg_dest/source and base_reg")
            reg = parse_register(tokens[1])
            rs1 = parse_register(tokens[2])
            instr = (opcode << 12) | (reg << 9) | (rs1 << 6)
            
        elif mnemonic == "JMP":
            # J-type: Opcode[15:12], Unused[11:8]=0, TargetAddr8[7:0]
            if len(tokens) < 2:
                raise ValueError("JMP requires target address")
            addr = parse_number(tokens[1])
            if addr < 0 or addr > 255:
                raise ValueError(f"Jump address {addr} out of 8-bit bounds (0-255)")
            instr = (opcode << 12) | addr
            
        elif mnemonic == "BR":
            # B-type: Opcode[15:12], Cond[11:9], U[8]=0, TargetAddr8[7:0]
            if len(tokens) < 3:
                raise ValueError("BR requires condition (BZ, BNZ, BC, BB) and target address")
            cond_str = tokens[1].upper()
            if cond_str in BRANCH_CONDS:
                cond = BRANCH_CONDS[cond_str]
            else:
                cond = parse_number(tokens[1])
                if cond < 0 or cond > 7:
                    raise ValueError(f"Condition code {cond} must be 3-bit (0-7)")
            addr = parse_number(tokens[2])
            if addr < 0 or addr > 255:
                raise ValueError(f"Branch address {addr} out of 8-bit bounds (0-255)")
            instr = (opcode << 12) | (cond << 9) | addr
            
    except Exception as e:
        raise ValueError(f"Line {line_num}: {str(e)}")
        
    return f"{instr:04X}"

def assemble_file(input_file, output_file):
    print(f"Assembling {input_file} to {output_file}...")
    if not os.path.exists(input_file):
        print(f"Error: Input file {input_file} does not exist.")
        sys.exit(1)
        
    hex_lines = []
    with open(input_file, "r") as f:
        for idx, line in enumerate(f, 1):
            try:
                hex_val = assemble_line(line, idx)
                if hex_val:
                    hex_lines.append(hex_val)
            except ValueError as e:
                print(f"Assembler Error: {e}")
                sys.exit(1)
                
    # Write Hex values
    with open(output_file, "w") as f:
        for val in hex_lines:
            f.write(val + "\n")
            
    print(f"Successfully assembled! {len(hex_lines)} instructions written.")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python assembler.py <input_asm_file> [output_hex_file]")
        sys.exit(1)
        
    in_file = sys.argv[1]
    out_file = sys.argv[2] if len(sys.argv) > 2 else "program.hex"
    assemble_file(in_file, out_file)
