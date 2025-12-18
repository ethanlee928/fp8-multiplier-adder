`timescale 1ns/1ps

module tb_fp8add;
    reg clk = 0;
    reg sign1;
    reg [3:0] exp1;
    reg [2:0] mant1;
    reg sign2;
    reg [3:0] exp2;
    reg [2:0] mant2;
    wire sign_out;
    wire [3:0] exp_out;
    wire [2:0] mant_out;

    fp8add dut (
        .sign1(sign1),
        .exp1(exp1),
        .mant1(mant1),
        .sign2(sign2),
        .exp2(exp2),
        .mant2(mant2),
        .sign_out(sign_out),
        .exp_out(exp_out),
        .mant_out(mant_out)
    );

    always #5 clk = ~clk;
    initial begin
        // tc1
        sign1 = 0; exp1 = 4'b0111; mant1 = 3'b100; // 1.5
        sign2 = 0; exp2 = 4'b0111; mant2 = 3'b100; // 1.5  --> 3.0
        #10;
        // tc2
        sign1 = 0; exp1 = 4'b0111; mant1 = 3'b100; // 1.5
        sign2 = 0; exp2 = 4'b0111; mant2 = 3'b000; // 1.0 --> 2.5
        #10;
        // tc3
        sign1 = 0; exp1 = 4'b1000; mant1 = 3'b000; // 2.0
        sign2 = 0; exp2 = 4'b0111; mant2 = 3'b000; // 1.0  --> 3.0
        #10;
        // tc4
        sign1 = 0; exp1 = 4'b1001; mant1 = 3'b100; // 6.0
        sign2 = 0; exp2 = 4'b0110; mant2 = 3'b000; // 0.5  --> 6.5
        #10;
        // tc5
        sign1 = 0; exp1 = 4'b0110; mant1 = 3'b000; // 0.5
        sign2 = 0; exp2 = 4'b0110; mant2 = 3'b000; // 0.5  --> 1
        #10;
        // tc6
        sign1 = 1; exp1 = 4'b0111; mant1 = 3'b100; // -1.5
        sign2 = 0; exp2 = 4'b1000; mant2 = 3'b000; //  2.0  --> 0.5
        #10;
        // tc7
        sign1 = 1; exp1 = 4'b1000; mant1 = 3'b100; // -3.0
        sign2 = 1; exp2 = 4'b0111; mant2 = 3'b100; // -1.5  --> -4.5
        #10;
        // tc8
        sign1 = 0; exp1 = 4'b0110; mant1 = 3'b110; // 0.875
        sign2 = 1; exp2 = 4'b1001; mant2 = 3'b001; // -4.5 --> -3.625
        #10;
        // tc9
        sign1 = 0; exp1 = 4'b1011; mant1 = 3'b010; // 20.0
        sign2 = 0; exp2 = 4'b0011; mant2 = 3'b101; //  0.1015625  --> 20.1015625
        #10;
        // tc10
        sign1 = 0; exp1 = 4'b0011; mant1 = 3'b101; //  0.1015625  --> 20.1015625
        sign2 = 0; exp2 = 4'b1011; mant2 = 3'b010; // 20.0
        #10;
        // tc11
        sign1 = 0; exp1 = 4'b0101; mant1 = 3'b000; // 0.25
        sign2 = 0; exp2 = 4'b0100; mant2 = 3'b000; // 0.125  --> 0.375
        #10;
        // tc12
        sign1 = 0; exp1 = 4'b1001; mant1 = 3'b110; // 7.0
        sign2 = 0; exp2 = 4'b0111; mant2 = 3'b110; // 1.75  --> 8.75
        #10;
        // tc13
        sign1 = 0; exp1 = 4'b0000; mant1 = 3'b000; // 0.0
        sign2 = 0; exp2 = 4'b0111; mant2 = 3'b100; // 1.5  --> 1.5
        #10;

        // edge cases
        sign1 = 1; exp1 = 4'b1111; mant1 = 3'b000; // -inf
        sign2 = 0; exp2 = 4'b0111; mant2 = 3'b100; // 1.5
        #10;
        sign1 = 0; exp1 = 4'b1111; mant1 = 3'b111; // NaN
        sign2 = 0; exp2 = 4'b0111; mant2 = 3'b110;
        #10;
        $finish;
    end

endmodule
