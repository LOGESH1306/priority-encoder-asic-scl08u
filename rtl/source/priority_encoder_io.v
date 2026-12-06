`timescale 1ns / 1ps

// Top-level Chip Wrapper for Priority Encoder with SCL CP8D 0.8 um IO Pads
module priority_encoder (
    input  wire [3:0] in,
    output wire [1:0] out,
    output wire       valid
);

    wire [3:0] in_core;
    wire [1:0] out_core;
    wire       valid_core;

    wire [1:0] out_inv_n;
    wire       valid_inv_n;
    wire [1:0] out_drv;
    wire       valid_drv;

    // Standard CMOS input pads (IPAD00)
    IPAD00 u_pad_in_0 (.PADIN(in[0]), .OUT1(in_core[0]));
    IPAD00 u_pad_in_1 (.PADIN(in[1]), .OUT1(in_core[1]));
    IPAD00 u_pad_in_2 (.PADIN(in[2]), .OUT1(in_core[2]));
    IPAD00 u_pad_in_3 (.PADIN(in[3]), .OUT1(in_core[3]));

    // Output pad driver buffer stages (INVR02 -> INVR05) to satisfy OTPD02/IN1 0.135 pF cap & slew limits
    (* keep = "true" *) INVR02 u_drv_out0_a (.IN1(out_core[0]),  .OUT1(out_inv_n[0]));
    (* keep = "true" *) INVR05 u_drv_out0_b (.IN1(out_inv_n[0]), .OUT1(out_drv[0]));

    (* keep = "true" *) INVR02 u_drv_out1_a (.IN1(out_core[1]),  .OUT1(out_inv_n[1]));
    (* keep = "true" *) INVR05 u_drv_out1_b (.IN1(out_inv_n[1]), .OUT1(out_drv[1]));

    (* keep = "true" *) INVR02 u_drv_val_a  (.IN1(valid_core),   .OUT1(valid_inv_n));
    (* keep = "true" *) INVR05 u_drv_val_b  (.IN1(valid_inv_n),  .OUT1(valid_drv));

    // 4 mA push-pull CMOS output pads (OTPD02)
    OTPD02 u_pad_out_0 (.IN1(out_drv[0]), .PAD(out[0]));
    OTPD02 u_pad_out_1 (.IN1(out_drv[1]), .PAD(out[1]));
    OTPD02 u_pad_valid (.IN1(valid_drv),  .PAD(valid));

    // Combinational priority encoder core
    priority_encoder_core u_core (
        .in    (in_core),
        .out   (out_core),
        .valid (valid_core)
    );

endmodule
