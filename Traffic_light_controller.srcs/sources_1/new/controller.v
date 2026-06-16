`timescale 1ns / 1ps

module controller(
    input clk,
    input X,       // Country road sensor (1 = car waiting)
    input rst,
    output reg [1:0] hw, cntry
);
    
    // Define parameters
    parameter RED = 2'b00, YELLOW = 2'b01, GREEN = 2'b10;
    
    parameter S0 = 3'b000, // HW: Green,  Country: Red
              S1 = 3'b001, // HW: Yellow, Country: Red
              S2 = 3'b010, // HW: Red,    Country: Red (Safe transition gap)
              S3 = 3'b011, // HW: Red,    Country: Green
              S4 = 3'b100; // HW: Red,    Country: Yellow

    // Hardware Delays (measured in clock cycles)
    localparam Y2RDELAY = 3;
    localparam R2GDELAY = 2;

    reg [2:0] PS, NS;     // Present and Next state
    reg [3:0] count;      // Internal hardware timer counter

    // 1. SEQUENTIAL BLOCK: State Transitions and Counter Update
    always @(posedge clk) begin
        if (rst) begin
            PS    <= S0;
            count <= 4'd0;
        end
        else begin
            PS <= NS;
            // Reset counter if we are transitioning to a brand-new state
            if (PS != NS) begin
                count <= 4'd0;
            end else begin
                count <= count + 1'b1; // Hold and count ticks inside the current state
            end
        end
    end
        
    // 2. COMBINATIONAL BLOCK: Output Assignment (Moore style)
    always @(*) begin 
        // Highly secure defaults to prevent cross-traffic accidents
        hw    = GREEN; 
        cntry = RED;
        
        case(PS)
            S0: begin hw = GREEN;  cntry = RED;    end
            S1: begin hw = YELLOW; cntry = RED;    end
            S2: begin hw = RED;    cntry = RED;    end
            S3: begin hw = RED;    cntry = GREEN;  end
            S4: begin hw = RED;    cntry = YELLOW; end
            default: begin hw = GREEN; cntry = RED; end
        endcase
    end
     
    // 3. COMBINATIONAL BLOCK: Next-State Logic (Using Counter values)
    always @(*) begin
        case(PS)
            // S0: Stay on Highway Green indefinitely until Country sensor X trips
            S0: begin
                if (X) NS = S1;
                else   NS = S0;
            end
            
            // S1: Wait for exactly Y2RDELAY cycles before dropping to Red
            S1: begin
                if (count == (Y2RDELAY - 1)) NS = S2;
                else                         NS = S1;
            end
            
            // S2: All Red safety buffer. Hold for R2GDELAY cycles
            S2: begin
                if (count == (R2GDELAY - 1)) NS = S3;
                else                         NS = S2;
            end
            
            // S3: Country Road Green. Loops back when the sensor goes empty
            S3: begin
                if (!X) NS = S4;
                else    NS = S3;
            end
            
            // S4: Country Yellow delay. Hold for Y2RDELAY, then restore Highway Green
            S4: begin
                if (count == (Y2RDELAY - 1)) NS = S0;
                else                         NS = S4;
            end
            
            default: NS = S0;
        endcase
    end

endmodule