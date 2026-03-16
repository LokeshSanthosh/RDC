`timescale 2ns / 1ps

// -----------------------------------------------------------------------------
// Module: rdc_reset_wait
// Description:
// Generates a delayed reset release by holding the output low for a fixed
// number of clock cycles after reset de-assertion.
//
// Functionality:
// - When resetn is asserted (active low), the shift register is cleared.
// - After resetn is released, a '1' is shifted into the register every cycle.
// - After NO_OF_CYCLES clock cycles, the LSB becomes '1', releasing reset.
//
// This structure is commonly used for:
//   • Reset synchronization
//   • Reset stabilization after power-up
//   • Ensuring downstream logic starts after a fixed delay
// -----------------------------------------------------------------------------

module rdc_reset_wait
    #(parameter NO_OF_CYCLES = 32  // Number of clock cycles to delay reset release
    )(
      input  logic clk,              // System clock
      input  logic resetn,           // Active-low asynchronous reset
      output logic reset_cycles_out  // Delayed reset output
    );

    // Shift register used to create a cycle-based delay
    // Width determines the number of delay cycles
    logic [NO_OF_CYCLES-1:0] reset_ff;
    
    // Shift register logic
    // On reset assertion -> clear register
    // After reset release -> shift in '1' every clock cycle
    always_ff @(posedge clk, negedge resetn) begin
        if(!resetn)
            reset_ff <= '0;  // Clear all bits during reset
        else
            // Shift right and insert '1' at MSB
            // This gradually fills the register with 1s
            reset_ff <= {1'b1, reset_ff[NO_OF_CYCLES-1:1]};
    end

    // Output becomes '1' after NO_OF_CYCLES clock cycles
    // because the inserted '1' propagates to the LSB
    assign reset_cycles_out = reset_ff[0];
            
endmodule

