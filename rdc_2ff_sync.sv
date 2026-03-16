`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// Module: rdc_2ff_sync
// Purpose:
// Implements a 2-flip-flop reset synchronizer.
//
// This module synchronizes an asynchronous active-low reset (reset_n)
// to the local clock domain using two sequential flip-flops.
//
// Why this is needed:
// When an asynchronous reset is released, it may violate setup/hold
// timing of flip-flops in the design. Using a two-flip-flop synchronizer
// reduces the probability of metastability and ensures the reset is
// safely released in the clock domain.
//
// Operation:
// • When reset_n is asserted (0), both flip-flops are cleared.
// • When reset_n is de-asserted (1), a '1' is propagated through
//   two flip-flops across two clock cycles.
// • The synchronized reset output becomes high after two clock cycles.
// -----------------------------------------------------------------------------

module rdc_2ff_sync(
  input  logic clk,          // System clock
  input  logic reset_n,      // Asynchronous active-low reset input
  output logic reset_n_out   // Synchronized reset output
);

    // First stage flip-flop of the synchronizer
    // Captures the asynchronous reset release
    logic rsync_1ff;

    // Sequential logic triggered on:
    // • Rising edge of clock
    // • Falling edge of asynchronous reset
    always_ff @(posedge clk, negedge reset_n) begin

        // When reset is asserted (reset_n = 0)
        // Clear both synchronization flip-flops
        if(!reset_n)
        begin
            rsync_1ff   <= 0;   // First stage reset
            reset_n_out <= 0;   // Second stage reset
        end

        // When reset is released (reset_n = 1)
        // propagate the reset through the synchronizer
        else
        begin
            rsync_1ff   <= 1;          // First stage captures reset release
            reset_n_out <= rsync_1ff;  // Second stage provides synchronized reset
        end
    end

endmodule
