`timescale 1ns / 1ps

module stimulus();

    // 1. UUT Interface Signals
    reg clk;
    reg rst;
    reg X;
    wire [1:0] hw;
    wire [1:0] cntry;

    // 2. Instantiate Unit Under Test
    controller uut (
        .clk(clk),
        .rst(rst),
        .X(X),
        .hw(hw),
        .cntry(cntry)
    );

    // 3. Clock Generation (100 MHz Clock - 10ns Period)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // 4. Extended Stimulus Sequence
    initial begin
        // --- Phase 0: System Boot & Hard Reset ---
        rst = 1'b1;
        X   = 1'b0;
        #25; // Hold reset across two full clock edges
        rst = 1'b0;
        
        // --- Phase 1: Long Stable Highway Window ---
        // Let the highway stay green for a prolonged duration to establish baseline
        #60;
        
        // --- Phase 2: First Country Vehicle Arrival ---
        @(posedge clk); #1; // Setup time buffer
        X = 1'b1; 
        
        // Hold the sensor high to let it completely transition through to Country Green
        #140; 
        
        // --- Phase 3: Vehicle Clears Out ---
        @(posedge clk); #1;
        X = 1'b0;
        
        // Wait for it to cycle back to Highway Green safely
        #80;

        // --- Phase 4: Rapid/Transient Sensor Blips ---
        // What happens if a car sensor trips briefly but leaves immediately?
        @(posedge clk); #1;
        X = 1'b1;
        #10; // Only 1 clock cycle
        @(posedge clk); #1;
        X = 1'b0; 
        #50; // Watch it safely service the cycle anyway

        // --- Phase 5: Heavy Country Road Traffic ---
        // Multiple cars arriving, holding the cross-street active for a massive window
        @(posedge clk); #1;
        X = 1'b1;
        #200; 

        // --- Phase 6: Emergency Mid-Cycle System Reset ---
        // Simulating a system override while country road is green
        @(posedge clk); #1;
        rst = 1'b1;
        #20;
        rst = 1'b0;
        X = 1'b0;

        // --- Phase 7: Final Cool Down Stabilization ---
        #100;
        
        $display(">>> Comprehensive Traffic Simulation Complete. <<<");
        $finish;
    end

    // ==========================================================================
    // 5. Perfect 6-Character Fixed ASCII Remapping Blocks
    // ==========================================================================
    // 48 bits = 6 bytes. Every string string MUST be exactly 6 characters.
    reg [47:0] hw_string;
    reg [47:0] cntry_string;
    reg [47:0] state_string;

    // Remap Highway Output Values
    always @(*) begin
        case(hw)
            2'b00:   hw_string = "RED   "; // Padded with spaces to hit 6 chars
            2'b01:   hw_string = "YELLOW";
            2'b10:   hw_string = "GREEN ";
            default: hw_string = "X_____";
        endcase
    end

    // Remap Country Output Values
    always @(*) begin
        case(cntry)
            2'b00:   cntry_string = "RED   ";
            2'b01:   cntry_string = "YELLOW";
            2'b10:   cntry_string = "GREEN ";
            default: cntry_string = "X_____";
        endcase
    end

    // Remap Internal State Enums for Direct Wave Reading
    always @(*) begin
        case(uut.PS)
            3'b000:  state_string = "HW_GRN"; // S0
            3'b001:  state_string = "HW_YEL"; // S1
            3'b010:  state_string = "AL_RED"; // S2 (All-Red Buffer)
            3'b011:  state_string = "CY_GRN"; // S3
            3'b100:  state_string = "CY_YEL"; // S4
            default: state_string = "REBOOT";
        endcase
    end

    // 6. Formatted Diagnostic Console Logger
    initial begin
        $monitor("Time=%4dt | Rst=%b | X=%b | State=%s | Count=%2d | HW=%s | Country=%s", 
                 $time, rst, X, state_string, uut.count, hw_string, cntry_string);
    end

endmodule