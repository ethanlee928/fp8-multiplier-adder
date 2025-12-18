module fp8add (
    input        sign1,
    input  [3:0] exp1,
    input  [2:0] mant1,

    input        sign2,
    input  [3:0] exp2,
    input  [2:0] mant2,

    output       sign_out,
    output [3:0] exp_out,
    output [2:0] mant_out
);

    // Detect special values
    wire is_nan      = (exp1 == 4'b1111 && mant1 == 3'b111) ||
                       (exp2 == 4'b1111 && mant2 == 3'b111);
    wire is_infinity = (exp1 == 4'b1111 && mant1 == 3'b000) ||
                       (exp2 == 4'b1111 && mant2 == 3'b000);

    // Determine larger exponent and alignment shift amount
    wire       exp1_gt_exp2 = (exp1 > exp2);
    wire [3:0] exp_aligned  = exp1_gt_exp2 ? exp1 : exp2;
    wire [3:0] exp_diff     = exp1_gt_exp2 ? (exp1 - exp2) : (exp2 - exp1);

    // Extend mantissas with implicit leading bit and guard bits
    wire [6:0] mant1_ext = {exp1 != 0, mant1, 3'b000};
    wire [6:0] mant2_ext = {exp2 != 0, mant2, 3'b000};

    // Align mantissas based on exponent difference
    wire [6:0] mant1_aligned = (exp_diff >= 7) 
                               ? (exp1_gt_exp2 ? mant1_ext : 7'b0)
                               : (exp1_gt_exp2 ? mant1_ext : (mant1_ext >> exp_diff));
    wire [6:0] mant2_aligned = (exp_diff >= 7)
                               ? (exp1_gt_exp2 ? 7'b0 : mant2_ext)
                               : (exp1_gt_exp2 ? (mant2_ext >> exp_diff) : mant2_ext);

    // Determine effective sign and subtraction direction
    wire signal_equal = (sign1 == sign2);
    wire mant1_bigger = (mant1_aligned >= mant2_aligned);
    assign sign_out = signal_equal ? sign1 : (mant1_bigger ? sign1 : sign2);

    // Perform addition or subtraction
    wire [7:0] mant_sum = signal_equal
                          ? ({1'b0, mant1_aligned} + {1'b0, mant2_aligned})
                          : (mant1_bigger
                             ? ({1'b0, mant1_aligned} - {1'b0, mant2_aligned})
                             : ({1'b0, mant2_aligned} - {1'b0, mant1_aligned}));

    // Normalize result
    wire       carry = mant_sum[7];
    wire [2:0] leading_zero_count = (exp_diff >= 7 || carry || mant_sum[6]) ? 3'd0 :
                                    mant_sum[5] ? 3'd1 :
                                    mant_sum[4] ? 3'd2 :
                                    mant_sum[3] ? 3'd3 : 3'd4;

    wire [6:0] mant_sum_zero_shifted = mant_sum[6:0] << leading_zero_count;
    wire [6:0] mant_sum_shifted = carry
                                  ? mant_sum[6:0]
                                  : {mant_sum_zero_shifted[5:0], 1'b0};

    // Round and finalize mantissa
    wire [2:0] mant_norm = mant_sum_shifted[6:4] + (mant_sum_shifted[3:0] >= 4'd8 ? 1'b1 : 1'b0);

    // Adjust exponent and detect overflow
    wire [3:0] exp_adjusted = exp_aligned + (carry ? 4'd1 : 4'd0) - leading_zero_count;
    wire       overflow     = (exp_adjusted > 4'b1111);

    // Assign outputs with special-case handling
    assign exp_out = is_nan      ? 4'b1111 :
                     is_infinity ? 4'b1111 :
                     overflow    ? 4'b1111 :
                                   exp_adjusted;

    assign mant_out = is_nan      ? 3'b111 :
                      is_infinity ? 3'b000 :
                      overflow    ? 3'b110 :
                                    mant_norm;

endmodule
