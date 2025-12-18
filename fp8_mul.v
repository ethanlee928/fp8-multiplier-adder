module fp8mul (
  input       sign1,
  input [3:0] exp1,
  input [2:0] mant1,

  input       sign2,
  input [3:0] exp2,
  input [2:0] mant2,

  output       sign_out,
  output [3:0] exp_out,
  output [2:0] mant_out
);
    parameter BIAS = 7;

    wire is_nan      = (exp1 == 4'b1111 && mant1 == 3'b111) || (exp2 == 4'b1111 && mant2 == 3'b111);
    wire is_zero     = (exp1 == 4'b0000 && mant1 == 3'b000) || (exp2 == 4'b0000 && mant2 == 3'b000);
    wire is_infinity = (exp1 == 4'b1111 && mant1 == 3'b000) || (exp2 == 4'b1111 && mant2 == 3'b000);

    wire [7:0] mant_mul        = ({exp1 != 0, mant1} * {exp2 != 0, mant2});    // normalize
    wire       carry           = mant_mul[7];
    wire [6:0] mant_mul_shift  = carry ? mant_mul[6:0] : {mant_mul[5:0], 1'b0};
    wire [2:0] mant_norm       = mant_mul_shift[6:4] + (mant_mul_shift[3:0] >= 8 ? 1'b1 : 1'b0); // rounding
    wire [3:0] exp_adjust      = exp1 + exp2 + (carry ? 1 : 0) - BIAS;
    wire       overflow        = exp_adjust > 4'b1111;
    wire       underflow       = exp_adjust < 4'b0000;

    assign sign_out = ((sign1 ^ sign2) && !(is_zero)) || is_nan;
    assign exp_out = is_nan ? 4'b1111 :
                     is_zero ? 4'b0000 :
                     overflow ? 4'b1111 :
                     exp_adjust;

    assign mant_out = is_nan ? 3'b111 :
                      (is_zero || is_infinity) ? 3'b000 :
                      overflow ? 3'b110 :
                      mant_norm;

endmodule
