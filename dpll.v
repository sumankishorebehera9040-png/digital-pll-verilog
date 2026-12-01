module dpll (
    input clk,        // High-speed system clock
    input reset,
    input ref_clk,    // Noisy reference clock
    output reg out_clk // Clean, synchronized output clock
);
    // Phase Detector
    reg ref_clk_d;
    wire phase_error = ref_clk ^ out_clk; 
    wire up = ref_clk & ~out_clk;
    wire down = ~ref_clk & out_clk;

    // Loop Filter (Simple up/down counter acting as integrator)
    reg [7:0] filter_reg;
    always @(posedge clk or posedge reset) begin
        if (reset) filter_reg <= 8'h80;
        else if (up) filter_reg <= filter_reg + 1;
        else if (down) filter_reg <= filter_reg - 1;
    end

    // NCO (Numerically Controlled Oscillator)
    reg [7:0] nco_acc;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            nco_acc <= 0; out_clk <= 0;
        end else begin
            nco_acc <= nco_acc + filter_reg;
            if (nco_acc < 8'h80) out_clk <= 0;
            else out_clk <= 1;
        end
    end
endmodule
