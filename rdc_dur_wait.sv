`timescale 1ns / 1ps

// -----------------------------------------------------------------------------
// Module: rdc_dur_wait
// Purpose:
// This module generates a delayed reset release based on a specific time
// duration. The delay is implemented using a counter derived from the
// system clock frequency.
//
// The reset output remains low for a programmable duration after reset
// de-assertion, then becomes high.
//
// Delay calculation:
// Number of clock cycles = (Clock Frequency / Time Unit) × Duration
//
// Example:
// If CLK_FREQ_HZ = 100 MHz
// and DURATION = 1000 microseconds
// then COUNT_MAX = (100_000_000 / 1_000_000) × 1000 = 100000 cycles
//
// Applications:
// • Reset stabilization after power-up
// • Reset domain crossing delay
// • Allowing clocks and PLLs to settle before releasing reset
// -----------------------------------------------------------------------------

module rdc_dur_wait
    #(parameter CLK_FREQ_HZ = 100_000_000, // System clock frequency (100 MHz)

      // Duration value used for delay calculation
      parameter DURATION = 1_000,          // Reset delay duration (e.g., 1000 units)

      // Time unit conversion constants
      parameter DURATION_US = 1_000_000,   // Used when duration is specified in microseconds
      parameter DURATION_MS = 1_000        // Used when duration is specified in milliseconds
    )
    (
    input  logic clk,           // System clock input
    input  logic resetn,        // Active-low asynchronous reset
    output logic reset_dur_out  // Reset output released after duration delay
    );

    // Calculate the maximum number of clock cycles required
    // for the desired reset delay duration
    localparam int COUNT_MAX = (CLK_FREQ_HZ / DURATION_US) * DURATION;

    // Determine counter width required to represent COUNT_MAX
    // $clog2 calculates the minimum number of bits needed
    localparam int COUNT = $clog2(COUNT_MAX);

    // Counter used to count clock cycles for the delay duration
    logic [COUNT-1:0] count;

    // Shift register used to generate delayed reset release
    logic [COUNT-1:0] reset_ff;
    
    // Sequential logic triggered on:
    // • Rising edge of clock
    // • Falling edge of reset (asynchronous reset)
    always_ff @(posedge clk, negedge resetn) begin

        // When reset is asserted (resetn = 0)
        // Clear counter, shift register, and output
        if(!resetn) begin
            reset_ff <= '0;
            count <= '0;
            reset_dur_out <= 0;
        end 

        // When reset is de-asserted (resetn = 1)
        else begin

            // Check if the required delay duration has been reached
            if(count == COUNT_MAX-1)begin

                // Reset counter for next cycle
                count <= '0;

                // Output delayed reset signal
                reset_dur_out <= reset_ff[4];

                // Clear shift register
                reset_ff <= '0;

            end else begin

                // Increment cycle counter
                count <= count + 1'b1;

                // Shift in '1' into the MSB of the shift register
                // This gradually propagates the '1' through the register
                reset_ff <= {1'b1, reset_ff[COUNT-1:1]};
            end
        end
    end

endmodule
