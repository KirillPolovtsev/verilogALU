
module alu_8bit (
    input  [7:0] A,        // Operand A
    input  [7:0] B,        // Operand B
    input  [3:0] opcode,   // Operation select
    output reg [7:0] result,   // ALU result
    output reg zero,           // Zero flag: set when result == 0
    output reg carry,          // Carry flag: set on unsigned overflow/borrow
    output reg overflow        // Overflow flag: set on signed overflow
);

    // Operation codes
    localparam OP_ADD = 4'b0000;  // Addition
    localparam OP_SUB = 4'b0001;  // Subtraction
    localparam OP_AND = 4'b0010;  // Bitwise AND
    localparam OP_OR  = 4'b0011;  // Bitwise OR
    localparam OP_XOR = 4'b0100;  // Bitwise XOR
    localparam OP_NOT = 4'b0101;  // Bitwise NOT (on A)
    localparam OP_SHL = 4'b0110;  // Shift left (A << 1)
    localparam OP_SHR = 4'b0111;  // Shift right (A >> 1)

    // Internal signals for arithmetic operations
    reg [8:0] temp_result;  // 9-bit to capture carry

    always @(*) begin
        // Default values
        temp_result = 9'b0;
        result = 8'b0;
        carry = 1'b0;
        overflow = 1'b0;

        case (opcode)
            OP_ADD: begin
                // Addition with carry detection
                temp_result = {1'b0, A} + {1'b0, B};
                result = temp_result[7:0];
                carry = temp_result[8];
                // Overflow: same sign inputs, different sign result
                overflow = (A[7] == B[7]) && (result[7] != A[7]);
            end

            OP_SUB: begin
                // Subtraction using 2's complement: A - B = A + (~B) + 1
                temp_result = {1'b0, A} - {1'b0, B};
                result = temp_result[7:0];
                // Carry (borrow): set if B > A (unsigned)
                carry = temp_result[8];
                // Overflow: different sign inputs, result sign differs from A
                overflow = (A[7] != B[7]) && (result[7] != A[7]);
            end

            OP_AND: begin
                result = A & B;
            end

            OP_OR: begin
                result = A | B;
            end

            OP_XOR: begin
                result = A ^ B;
            end

            OP_NOT: begin
                result = ~A;
            end

            OP_SHL: begin
                // Shift left: MSB goes to carry
                carry = A[7];
                result = A << 1;
            end

            OP_SHR: begin
                // Shift right: LSB goes to carry
                carry = A[0];
                result = A >> 1;
            end

            default: begin
                result = 8'b0;
            end
        endcase

        // Zero flag: set when result is zero
        zero = (result == 8'b0);
    end

endmodule
