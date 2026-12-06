module priority_encoder (valid,
    in,
    out);
 output valid;
 input [3:0] in;
 output [1:0] out;

 wire _0_;
 wire _1_;
 wire valid_core;
 wire valid_drv;
 wire valid_inv_n;
 wire [3:0] in_core;
 wire [1:0] out_core;
 wire [1:0] out_drv;
 wire [1:0] out_inv_n;

 INVR00 _2_ (.OUT1(_0_),
    .IN1(in_core[3]));
 INVR00 _3_ (.OUT1(_1_),
    .IN1(in_core[1]));
 ORND00 _4_ (.OUT1(out_core[0]),
    .IN1(in_core[2]),
    .IN2(_1_),
    .IN3(_0_));
 OR2100 _5_ (.OUT1(out_core[1]),
    .IN1(in_core[3]),
    .IN2(in_core[2]));
 OR3100 _6_ (.OUT1(valid_core),
    .IN1(in_core[1]),
    .IN2(in_core[0]),
    .IN3(out_core[1]));
 INVR02 u_drv_out0_a (.OUT1(out_inv_n[0]),
    .IN1(out_core[0]));
 INVR05 u_drv_out0_b (.OUT1(out_drv[0]),
    .IN1(out_inv_n[0]));
 INVR02 u_drv_out1_a (.OUT1(out_inv_n[1]),
    .IN1(out_core[1]));
 INVR05 u_drv_out1_b (.OUT1(out_drv[1]),
    .IN1(out_inv_n[1]));
 INVR02 u_drv_val_a (.OUT1(valid_inv_n),
    .IN1(valid_core));
 INVR05 u_drv_val_b (.OUT1(valid_drv),
    .IN1(valid_inv_n));
 IPAD00 u_pad_in_0 (.PADIN(in[0]),
    .OUT1(in_core[0]));
 IPAD00 u_pad_in_1 (.PADIN(in[1]),
    .OUT1(in_core[1]));
 IPAD00 u_pad_in_2 (.PADIN(in[2]),
    .OUT1(in_core[2]));
 IPAD00 u_pad_in_3 (.PADIN(in[3]),
    .OUT1(in_core[3]));
 OTPD02 u_pad_out_0 (.IN1(out_drv[0]),
    .PAD(out[0]));
 OTPD02 u_pad_out_1 (.IN1(out_drv[1]),
    .PAD(out[1]));
 OTPD02 u_pad_valid (.IN1(valid_drv),
    .PAD(valid));
endmodule
