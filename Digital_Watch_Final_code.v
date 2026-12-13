// Digital Watch Final code 
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.10.2025 00:55:00
// Design Name: 
// Module Name: digital_watch
// Project Name: 
// Target Devices: Artix-7
// Tool Versions: 
// Description: A complete multi-function digital watch with stopwatch, timer, 
//              set mode, minutes counter, and LED indicators.
// 
// Dependencies: None
// 
// Revision:
// Revision 1.07 - Expanded lap LEDs to 6, blink all 7 LEDs on timer finish.
// Revision 1.06 - Implemented cumulative lap LEDs (2), blink all LEDs on finish, stopped set mode digit blink.
// Revision 1.05 - Added cumulative lap LEDs and fixed set-mode display blink rate.
// Revision 1.04 - Corrected set logic, decoupled LEDs, and confirmed timer-stop functionality.
// Revision 1.03 - Fixed multiple driver error for 'running' signal.
// Revision 1.02 - Timer stops on completion, all LEDs blink, timer can set minutes, lap LED works in timer mode.
// Revision 1.01 - Added minutes counter, lap LED, and 4-blink sequence.
// Revision 1.00 - Initial fix with robust debouncer.
// Additional Comments:
// This is the final, fully-featured and debugged version.
//////////////////////////////////////////////////////////////////////////////////


/**
 * Module: digital_watch (Final Version)
 * * Description:
 * A multi-function digital watch with two primary modes, a time-setting mode,
 * and LED indicators, driving an 8-digit common anode 7-segment display.
 */
module digital_watch
#(
    parameter CLK_FREQ = 100_000_000
)
(
    input  wire clk,
    input  wire reset,
    // Push Button Inputs
    input  wire btn_mode,
    input  wire btn_start,
    input  wire btn_pause,
    input  wire btn_lap,
    input  wire btn_set,
    
    output wire [6:0] seg,
    output wire [7:0] an,
    output wire led,       // Main timer completion LED
    output wire led_lap,   // Lap 1 indicator
    output wire led_lap2,  // Lap 2 indicator
    output wire led_lap3,  // Lap 3 indicator
    output wire led_lap4,  // Lap 4 indicator
    output wire led_lap5,  // Lap 5 indicator
    output wire led_lap6   // Lap 6 indicator
);
    // ============================================================================
    // 1. Parameters and State Declarations
    // ============================================================================
    localparam MODE_STOPWATCH = 1'b0;
    localparam MODE_TIMER     = 1'b1;

    // Set Mode states
    localparam SET_OFF      = 2'b00;
    localparam SET_SECONDS  = 2'b01;
    localparam SET_MINUTES  = 2'b10;
    
    reg  mode = MODE_STOPWATCH; // Current active mode
    reg  running = 1'b0;        // 0=Paused, 1=Running
    reg [1:0] set_state = SET_OFF; // State for the set mode
    
    // Timekeeping registers
    reg [6:0] minutes = 0;            // Minutes counter
    reg [6:0] count = 0;              // Main counter for seconds (0-59)
    reg [13:0] lap_time = 0;          // Captured lap time (not displayed)
    reg [6:0] set_seconds_value = 0;  // Temporary value for setting seconds
    reg [6:0] set_minutes_value = 0;  // Temporary value for setting minutes
    reg [6:0] timer_preset_seconds = 59; // Stored value for the timer countdown seconds
    reg [6:0] timer_preset_minutes = 0;  // Stored value for the timer countdown minutes

    // Debounced button press signals (single-cycle ticks)
    wire mode_tick, start_tick, pause_tick, lap_tick, set_tick;

    // ============================================================================
    // 2. Button Debounce Instantiations
    // ============================================================================
    debounce #( .CLK_FREQ(CLK_FREQ) ) mode_btn_unit ( .clk(clk), .reset(reset), .button_in(btn_mode), .button_out(mode_tick) );
    debounce #( .CLK_FREQ(CLK_FREQ) ) start_btn_unit ( .clk(clk), .reset(reset), .button_in(btn_start), .button_out(start_tick) );
    debounce #( .CLK_FREQ(CLK_FREQ) ) pause_btn_unit ( .clk(clk), .reset(reset), .button_in(btn_pause), .button_out(pause_tick) );
    debounce #( .CLK_FREQ(CLK_FREQ) ) lap_btn_unit ( .clk(clk), .reset(reset), .button_in(btn_lap), .button_out(lap_tick) );
    debounce #( .CLK_FREQ(CLK_FREQ) ) set_btn_unit ( .clk(clk), .reset(reset), .button_in(btn_set), .button_out(set_tick) ); 

    // ============================================================================
    // 3. Control Logic (Mode, State, Set, and Lap)
    // ============================================================================

    // Set Mode Logic: cycle through OFF -> SET_SECONDS -> SET_MINUTES -> OFF
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            set_state <= SET_OFF;
        end 
        else if (set_tick) begin
            if (set_state == SET_MINUTES) begin
                // Exiting set mode, save both values
                timer_preset_seconds <= set_seconds_value;
                timer_preset_minutes <= set_minutes_value;
                set_state <= SET_OFF;
            end else begin
                set_state <= set_state + 1; // Cycle 0->1->2
            end
        end
    end

    // Set Time Value Incrementer
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            set_seconds_value <= 0;
            set_minutes_value <= 0;
        end else if (start_tick) begin
            case(set_state)
                SET_SECONDS: begin
                    if (set_seconds_value == 59) set_seconds_value <= 0;
                    else set_seconds_value <= set_seconds_value + 1;
                end
                SET_MINUTES: begin
                    if (set_minutes_value == 99) set_minutes_value <= 0;
                    else set_minutes_value <= set_minutes_value + 1;
                end
            endcase
        end
    end

    // Mode selection logic: toggle on button press (only if not in set mode)
    always @(posedge clk or posedge reset) begin
        if (reset)
            mode <= MODE_STOPWATCH;
        else if (mode_tick && set_state == SET_OFF)
            mode <= ~mode;
    end
    
    // Forward declaration of the pulse that stops the timer
    wire action_complete_pulse;

    // Running state control logic (only if not in set mode)
    // All logic driving 'running' is now in this single block.
    always @(posedge clk or posedge reset) begin
        if (reset)
            running <= 1'b0;
        // High priority: Stop the timer if the action_complete_pulse fires
        else if (action_complete_pulse)
            running <= 1'b0;
        else if (start_tick && set_state == SET_OFF)
            running <= 1'b1;
        else if (pause_tick && set_state == SET_OFF)
            running <= 1'b0;
    end
    
    // Lap time capture logic (controls lap_time value and cumulative lap LEDs up to 6)
    reg led_lap_reg  = 0;
    reg led_lap2_reg = 0;
    reg led_lap3_reg = 0;
    reg led_lap4_reg = 0;
    reg led_lap5_reg = 0;
    reg led_lap6_reg = 0;
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            lap_time <= 0;
            led_lap_reg <= 0;
            led_lap2_reg <= 0;
            led_lap3_reg <= 0;
            led_lap4_reg <= 0;
            led_lap5_reg <= 0;
            led_lap6_reg <= 0;
        end
        // When paused, mode changes, or set mode entered, turn off all lap LEDs
        else if ((lap_tick && !running) || mode_tick || set_tick) begin
            led_lap_reg <= 0;
            led_lap2_reg <= 0;
            led_lap3_reg <= 0;
            led_lap4_reg <= 0;
            led_lap5_reg <= 0;
            led_lap6_reg <= 0;
        end
        // When running in EITHER mode, the lap button CAPTURES the time and turns on LEDs sequentially
        else if (lap_tick && set_state == SET_OFF && running) begin
            lap_time <= {minutes, count}; // Capture full MM:SS
            if (led_lap_reg == 0) led_lap_reg <= 1'b1;
            else if (led_lap2_reg == 0) led_lap2_reg <= 1'b1;
            else if (led_lap3_reg == 0) led_lap3_reg <= 1'b1;
            else if (led_lap4_reg == 0) led_lap4_reg <= 1'b1;
            else if (led_lap5_reg == 0) led_lap5_reg <= 1'b1;
            else if (led_lap6_reg == 0) led_lap6_reg <= 1'b1;
            // If all are on, do nothing
        end
    end

    // ============================================================================
    // 4. Timekeeping Logic (1-Second Tick and Main Counter)
    // ============================================================================
    reg [26:0] one_sec_counter = 0;
    wire one_sec_tick;
    
    // 1-second tick generator
    always @(posedge clk or posedge reset) begin
        if (reset)
            one_sec_counter <= 0;
        else if (running) begin
            if (one_sec_counter == CLK_FREQ - 1)
                one_sec_counter <= 0;
            else
                one_sec_counter <= one_sec_counter + 1;
        end
    end
    assign one_sec_tick = (running && (one_sec_counter == CLK_FREQ - 1));

    // Main counter logic for Minutes and Seconds
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            count <= 0;
            minutes <= 0;
        // When paused in EITHER mode, the lap button RESETS the time
        end else if (lap_tick && set_state == SET_OFF && !running) begin
            count <= 0;
            minutes <= 0;
        // On mode change or exiting set mode, reset time
        end else if (mode_tick || (set_tick && set_state == SET_OFF)) begin
            minutes <= (~mode == MODE_TIMER) ? timer_preset_minutes : 0; 
            count <= (~mode == MODE_TIMER) ? timer_preset_seconds : 0; 
        end else if (one_sec_tick) begin
            if (mode == MODE_STOPWATCH) begin // Count Up
                if (count == 59) begin
                    count <= 0;
                    if (minutes == 99) minutes <= 0; // Minutes wrap at 99
                    else minutes <= minutes + 1;
                end else count <= count + 1;
            end else begin // MODE_TIMER: Count Down
                if (count == 0 && minutes == 0) begin
                    // Timer is done. Do nothing. It will be stopped by the 'running' logic block.
                end else if (count == 0) begin
                    count <= 59;
                    minutes <= minutes - 1;
                end else begin
                    count <= count - 1;
                end
            end
        end
    end
    
    // ============================================================================
    // 5. LED Blink Logic (4 Blinks)
    // ============================================================================
    assign action_complete_pulse = one_sec_tick && (mode == MODE_TIMER && count == 1 && minutes == 0);

    reg [3:0] blink_state = 0; // 0:IDLE, 1:ON1..8:OFF4
    reg [24:0] blink_timer = 0; 
    localparam BLINK_DELAY = 25'd20_000_000; // 200ms delay
    reg blink_on = 0; // Single signal to control blinking

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            blink_state <= 0;
            blink_timer <= 0;
            blink_on <= 0;
        end else begin
            case (blink_state)
                0: if (action_complete_pulse) begin blink_state <= 1; blink_on <= 1; blink_timer <= 0; end
                1: if (blink_timer == BLINK_DELAY - 1) begin blink_state <= 2; blink_on <= 0; blink_timer <= 0; end else blink_timer <= blink_timer + 1;
                2: if (blink_timer == BLINK_DELAY - 1) begin blink_state <= 3; blink_on <= 1; blink_timer <= 0; end else blink_timer <= blink_timer + 1;
                3: if (blink_timer == BLINK_DELAY - 1) begin blink_state <= 4; blink_on <= 0; blink_timer <= 0; end else blink_timer <= blink_timer + 1;
                4: if (blink_timer == BLINK_DELAY - 1) begin blink_state <= 5; blink_on <= 1; blink_timer <= 0; end else blink_timer <= blink_timer + 1;
                5: if (blink_timer == BLINK_DELAY - 1) begin blink_state <= 6; blink_on <= 0; blink_timer <= 0; end else blink_timer <= blink_timer + 1;
                6: if (blink_timer == BLINK_DELAY - 1) begin blink_state <= 7; blink_on <= 1; blink_timer <= 0; end else blink_timer <= blink_timer + 1;
                7: if (blink_timer == BLINK_DELAY - 1) begin blink_state <= 8; blink_on <= 0; blink_timer <= 0; end else blink_timer <= blink_timer + 1;
                8: if (blink_timer == BLINK_DELAY - 1) begin blink_state <= 0; blink_timer <= 0; end else blink_timer <= blink_timer + 1;
                default: blink_state <= 0;
            endcase
        end
    end
    
    // ALL LEDs are controlled by the blinker when it's active
    assign led = (blink_state != 0) ? blink_on : 1'b0; // Main LED always off unless blinking
    assign led_lap = (blink_state != 0) ? blink_on : led_lap_reg;
    assign led_lap2 = (blink_state != 0) ? blink_on : led_lap2_reg;
    assign led_lap3 = (blink_state != 0) ? blink_on : led_lap3_reg;
    assign led_lap4 = (blink_state != 0) ? blink_on : led_lap4_reg;
    assign led_lap5 = (blink_state != 0) ? blink_on : led_lap5_reg;
    assign led_lap6 = (blink_state != 0) ? blink_on : led_lap6_reg;

    // ============================================================================
    // 6. Display Logic (Multiplexing, BCD Conversion, and 7-Segment Driver)
    // ============================================================================
    // BCD Conversion for display
    wire [3:0] main_tens  = count / 10;
    wire [3:0] main_units = count % 10;
    wire [3:0] min_tens   = minutes / 10;
    wire [3:0] min_units  = minutes % 10;
    wire [3:0] set_sec_tens  = set_seconds_value / 10;
    wire [3:0] set_sec_units = set_seconds_value % 10;
    wire [3:0] set_min_tens  = set_minutes_value / 10;
    wire [3:0] set_min_units = set_minutes_value % 10;
    
    // Display multiplexing
    reg [24:0] refresh_counter = 0; 
    always @(posedge clk) refresh_counter <= refresh_counter + 1;
    wire [2:0] anode_selector = refresh_counter[19:17]; // ~760Hz refresh rate
    // wire blink_digit = refresh_counter[24]; // Removed: No blinking in set mode anymore
    
    reg [7:0] current_anode;
    reg [3:0] data_to_display;
    reg [6:0] current_segments;

    // Data router: selects which data to show on which digit
    always @(*) begin
        current_anode = 8'b11111111; // Default: all off
        data_to_display = 15;        // Default: blank
        
        if (set_state != SET_OFF) begin
            // Display for Set Mode: "SEt MM SS" STEADY
            case (anode_selector)
                // Display seconds (SS)
                3'd0: begin current_anode = 8'b11111110; data_to_display = set_sec_units; end
                3'd1: begin current_anode = 8'b11111101; data_to_display = set_sec_tens;  end
                // Display minutes (MM)
                3'd2: begin current_anode = 8'b11111011; data_to_display = set_min_units; end
                3'd3: begin current_anode = 8'b11110111; data_to_display = set_min_tens;  end
                // Display "SEt"
                3'd6: begin current_anode = 8'b10111111; data_to_display = 12; end // E
                3'd7: begin current_anode = 8'b01111111; data_to_display = 10; end // S
                default: ;
            endcase
        end else begin
            // Display for Normal Operation: "S MMSS" or "t MMSS"
            case (anode_selector)
                3'd0: begin current_anode = 8'b11111110; data_to_display = main_units; end // Seconds units
                3'd1: begin current_anode = 8'b11111101; data_to_display = main_tens;  end // Seconds tens
                3'd2: begin current_anode = 8'b11111011; data_to_display = min_units;  end // Minutes units
                3'd3: begin current_anode = 8'b11110111; data_to_display = min_tens;   end // Minutes tens
                3'd7: begin
                    current_anode = 8'b01111111;
                    data_to_display = (mode == MODE_STOPWATCH) ? 10 : 11; // S or t
                end
                default: ;
            endcase
        end
    end
    
    // 7-Segment Decoder for COMMON ANODE display (0=ON, 1=OFF)
    always @(*) begin
        case (data_to_display)
            4'd0: current_segments = 7'b1000000; 4'd1: current_segments = 7'b1111001;
            4'd2: current_segments = 7'b0100100; 4'd3: current_segments = 7'b0110000;
            4'd4: current_segments = 7'b0011001; 4'd5: current_segments = 7'b0010010;
            4'd6: current_segments = 7'b0000010; 4'd7: current_segments = 7'b1111000;
            4'd8: current_segments = 7'b0000000; 4'd9: current_segments = 7'b0010000;
            10:   current_segments = 7'b0010010; // S
            11:   current_segments = 7'b0000111; // t (lowercase)
            12:   current_segments = 7'b0000110; // E
            13:   current_segments = 7'b1000111; // L
            default: current_segments = 7'b1111111; // Blank/Off
        endcase
    end

    assign seg = current_segments;
    assign an = current_anode;

endmodule
//debounce logic
module debounce
#(
    parameter CLK_FREQ = 100_000_000,
    parameter STABLE_TIME_MS = 20
)
(
    input  wire clk,
    input  wire reset,
    input  wire button_in,
    output wire button_out
);

    localparam integer COUNTER_MAX  = (CLK_FREQ / 1000) * STABLE_TIME_MS;
    localparam integer COUNTER_BITS = $clog2(COUNTER_MAX);

    // --- Stage 1: Synchronizer ---
    reg [1:0] sync_regs;
    always @(posedge clk or posedge reset) begin
        if (reset)
            sync_regs <= 2'b00;
        else
            sync_regs <= {sync_regs[0], button_in};
    end
    wire synchronized_in = sync_regs[1];

    // --- Stage 2: Debounce logic ---
    reg [COUNTER_BITS-1:0] debounce_counter = 0;
    reg debounced_state = 0;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            debounce_counter <= 0;
            debounced_state  <= 0;
        end else begin
            if (synchronized_in != debounced_state) begin
                // Increment until stable for required time
                if (debounce_counter >= COUNTER_MAX) begin
                    debounced_state  <= synchronized_in;
                    debounce_counter <= 0;
                end else begin
                    debounce_counter <= debounce_counter + 1;
                end
            end else begin
                debounce_counter <= 0;
            end
        end
    end

    // --- Stage 3: Edge detector ---
    reg prev_debounced_state = 0;
    always @(posedge clk or posedge reset) begin
        if (reset)
            prev_debounced_state <= 0;
        else
            prev_debounced_state <= debounced_state;
    end

    assign button_out = debounced_state && !prev_debounced_state;

endmodule
