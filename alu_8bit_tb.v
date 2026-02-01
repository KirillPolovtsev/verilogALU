`timescale 1ns / 1ps

module alu_8bit_tb;

    // Testbench signals
    reg  [7:0] A;
    reg  [7:0] B;
    reg  [3:0] opcode;
    wire [7:0] result;
    wire zero;
    wire carry;
    wire overflow;

    // Operation codes (must match alu_8bit.v)
    localparam OP_ADD = 4'b0000;
    localparam OP_SUB = 4'b0001;
    localparam OP_AND = 4'b0010;
    localparam OP_OR  = 4'b0011;
    localparam OP_XOR = 4'b0100;
    localparam OP_NOT = 4'b0101;
    localparam OP_SHL = 4'b0110;
    localparam OP_SHR = 4'b0111;

    // Instantiate the ALU
    alu_8bit uut (
        .A(A),
        .B(B),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .carry(carry),
        .overflow(overflow)
    );

    // Test counter
    integer test_num;
    integer errors;

    // Task to display results
    task display_result;
        input [63:0] op_name;  // 8 characters max
        begin
            $display("Test %0d: %s | A=%h B=%h | Result=%h | Z=%b C=%b V=%b",
                     test_num, op_name, A, B, result, zero, carry, overflow);
        end
    endtask

    // Task to check expected values
    task check_result;
        input [7:0] expected_result;
        input expected_zero;
        input expected_carry;
        input expected_overflow;
        begin
            if (result !== expected_result || zero !== expected_zero ||
                carry !== expected_carry || overflow !== expected_overflow) begin
                $display("  ERROR: Expected Result=%h Z=%b C=%b V=%b",
                         expected_result, expected_zero, expected_carry, expected_overflow);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $display("        8-bit ALU Testbench Started");
        
        test_num = 0;
        errors = 0;

        // Test ADD operations
        // Test 1: Simple addition
        test_num = test_num + 1;
        A = 8'h05; B = 8'h03; opcode = OP_ADD; #10;
        display_result("ADD");
        check_result(8'h08, 0, 0, 0);

        // Test 2: Addition with carry (unsigned overflow)
        test_num = test_num + 1;
        A = 8'hFF; B = 8'h01; opcode = OP_ADD; #10;
        display_result("ADD");
        check_result(8'h00, 1, 1, 0);  // Zero and Carry set

        // Test 3: Addition with signed overflow (positive + positive = negative)
        test_num = test_num + 1;
        A = 8'h7F; B = 8'h01; opcode = OP_ADD; #10;  // 127 + 1 = -128 (overflow)
        display_result("ADD");
        check_result(8'h80, 0, 0, 1);  // Overflow set

        // Test 4: Addition resulting in zero
        test_num = test_num + 1;
        A = 8'h00; B = 8'h00; opcode = OP_ADD; #10;
        display_result("ADD");
        check_result(8'h00, 1, 0, 0);  // Zero set

        // Test SUB operations

        // Test 5: Simple subtraction
        test_num = test_num + 1;
        A = 8'h10; B = 8'h05; opcode = OP_SUB; #10;
        display_result("SUB");
        check_result(8'h0B, 0, 0, 0);

        // Test 6: Subtraction with borrow (A < B unsigned)
        test_num = test_num + 1;
        A = 8'h05; B = 8'h10; opcode = OP_SUB; #10;
        display_result("SUB");
        check_result(8'hF5, 0, 1, 0);  // Carry (borrow) set

        // Test 7: Subtraction with signed overflow
        test_num = test_num + 1;
        A = 8'h80; B = 8'h01; opcode = OP_SUB; #10;  // -128 - 1 = 127 (overflow)
        display_result("SUB");
        check_result(8'h7F, 0, 0, 1);  // Overflow set

        // Test 8: Subtraction resulting in zero
        test_num = test_num + 1;
        A = 8'h42; B = 8'h42; opcode = OP_SUB; #10;
        display_result("SUB");
        check_result(8'h00, 1, 0, 0);  // Zero set


        // Test 9: AND operation
        test_num = test_num + 1;
        A = 8'hF0; B = 8'h0F; opcode = OP_AND; #10;
        display_result("AND");
        check_result(8'h00, 1, 0, 0);  // Zero set

        // Test 10: AND operation
        test_num = test_num + 1;
        A = 8'hAA; B = 8'hFF; opcode = OP_AND; #10;
        display_result("AND");
        check_result(8'hAA, 0, 0, 0);

        // Test 11: OR operation
        test_num = test_num + 1;
        A = 8'hF0; B = 8'h0F; opcode = OP_OR; #10;
        display_result("OR");
        check_result(8'hFF, 0, 0, 0);

        // Test 12: OR with zero
        test_num = test_num + 1;
        A = 8'h00; B = 8'h00; opcode = OP_OR; #10;
        display_result("OR");
        check_result(8'h00, 1, 0, 0);  // Zero set

        // Test 13: XOR operation
        test_num = test_num + 1;
        A = 8'hAA; B = 8'h55; opcode = OP_XOR; #10;
        display_result("XOR");
        check_result(8'hFF, 0, 0, 0);

        // Test 14: XOR same values (should be zero)
        test_num = test_num + 1;
        A = 8'hAB; B = 8'hAB; opcode = OP_XOR; #10;
        display_result("XOR");
        check_result(8'h00, 1, 0, 0);  // Zero set

        // Test 15: NOT operation
        test_num = test_num + 1;
        A = 8'h00; B = 8'h00; opcode = OP_NOT; #10;
        display_result("NOT");
        check_result(8'hFF, 0, 0, 0);

        // Test 16: NOT operation
        test_num = test_num + 1;
        A = 8'hFF; B = 8'h00; opcode = OP_NOT; #10;
        display_result("NOT");
        check_result(8'h00, 1, 0, 0);  // Zero set

        // Test 17: Shift left
        test_num = test_num + 1;
        A = 8'h01; B = 8'h00; opcode = OP_SHL; #10;
        display_result("SHL");
        check_result(8'h02, 0, 0, 0);

        // Test 18: Shift left with carry
        test_num = test_num + 1;
        A = 8'h80; B = 8'h00; opcode = OP_SHL; #10;
        display_result("SHL");
        check_result(8'h00, 1, 1, 0);  // Zero and Carry set

        // Test 19: Shift right
        test_num = test_num + 1;
        A = 8'h80; B = 8'h00; opcode = OP_SHR; #10;
        display_result("SHR");
        check_result(8'h40, 0, 0, 0);

        // Test 20: Shift right with carry
        test_num = test_num + 1;
        A = 8'h01; B = 8'h00; opcode = OP_SHR; #10;
        display_result("SHR");
        check_result(8'h00, 1, 1, 0);  // Zero and Carry set

        $display("Errors: %0d", errors);
        if (errors == 0)
            $display("No fails");
        else
            $display("FAILED");

        $finish;
    end

endmodule
