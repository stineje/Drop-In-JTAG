// SPDX-License-Identifier: Apache-2.0

`default_nettype none

module chip_core #(
    parameter NUM_INPUT_PADS,
    parameter NUM_BIDIR_PADS,
    parameter NUM_ANALOG_PADS
    )(
    `ifdef USE_POWER_PINS
    inout  wire VDD,
    inout  wire VSS,
    `endif

    input  wire clk,       // clock
    input  wire rst_n,     // reset (active low)

    input  wire [NUM_INPUT_PADS-1:0] input_in,   // Input value
    output wire [NUM_INPUT_PADS-1:0] input_pu,   // Pull-up
    output wire [NUM_INPUT_PADS-1:0] input_pd,   // Pull-down

    input  wire [NUM_BIDIR_PADS-1:0] bidir_in,   // Input value
    output wire [NUM_BIDIR_PADS-1:0] bidir_out,  // Output value
    output wire [NUM_BIDIR_PADS-1:0] bidir_oe,   // Output enable
    output wire [NUM_BIDIR_PADS-1:0] bidir_cs,   // Input type (0=CMOS Buffer, 1=Schmitt Trigger)
    output wire [NUM_BIDIR_PADS-1:0] bidir_sl,   // Slew rate (0=fast, 1=slow)
    output wire [NUM_BIDIR_PADS-1:0] bidir_ie,   // Input enable
    output wire [NUM_BIDIR_PADS-1:0] bidir_pu,   // Pull-up
    output wire [NUM_BIDIR_PADS-1:0] bidir_pd,   // Pull-down

    inout  wire [NUM_ANALOG_PADS-1:0] analog  // Analog
);

    // Pad map
    //   clk          -> sysclk
    //   rst_n        -> sys_reset (inverted)
    //   input_in[0]  -> trst (active low)
    //   input_in[1]  -> tck
    //   input_in[2]  -> tdi
    //   input_in[3]  -> tms
    //   bidir_out[0] <- tdo
    //   bidir_out[1] <- success
    //   bidir_out[2] <- fail

    wire tdo, success, fail;

    top_accum i_top_accum (
        .tck       (input_in[1]),
        .tdi       (input_in[2]),
        .tms       (input_in[3]),
        .trst      (input_in[0]),
        .tdo       (tdo),
        .sysclk    (clk),
        .sys_reset (~rst_n),
        .success   (success),
        .fail      (fail)
    );

    // IEEE 1149.1: undriven TRST, TDI and TMS read as logic 1; TCK held low
    assign input_pu = 4'b1101;
    assign input_pd = 4'b0010;

    // bidir[2:0] are outputs, the rest are disabled
    assign bidir_out = {{(NUM_BIDIR_PADS-3){1'b0}}, fail, success, tdo};
    assign bidir_oe  = {{(NUM_BIDIR_PADS-3){1'b0}}, 3'b111};
    assign bidir_cs  = '0;
    assign bidir_sl  = '0;
    assign bidir_ie  = '0;
    assign bidir_pu  = '0;
    assign bidir_pd  = '0;

    logic _unused;
    assign _unused = &bidir_in;

endmodule

`default_nettype wire
