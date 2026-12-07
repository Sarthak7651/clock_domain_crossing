module display_mgr#
    (
    parameter SYS_CLK_FREQ = 50,    // System clock frequency in MHz
    parameter FDMA_WID     = 64,    // Width of input FDMA data
    // E-Ink display specifications
    parameter EPD_WID      = 8,     // Width of EPD (E-Ink) data output
    parameter EPD_FREQ     = 25,    // Pixel clock frequency for EPD (MHz)
    parameter EPD_H        = 1200,  // Display width (horizontal resolution)
    parameter EPD_V        = 825,   // Display height (vertical resolution)
    parameter PERIOD_CNT   = 10,    // Number of frames per full screen refresh
    // Timing parameters (in ms or ns)
    parameter tFdly        = 0,     // Delay between frames (ms)
    parameter tLEdly       = 40,    // XLE signal setup delay (ns)
    parameter tLEw         = 40,    // XLE signal width (ns)
    parameter tLEoff       = 200    // XLE signal off time (ns)
    )
    (
    input wire                      clk,
    input wire                      epd_clk,     // EPD pixel clock
    input wire                      rst_n,       // Active-low reset

    input wire                      s_flag,      // Start refresh trigger
    output reg  [7:0]               period_cnt,  // Frame refresh cycle counter
    output reg                      d_busy,      // Indicates screen is refreshing
    output reg                      d_fflag,     // Refresh completion flag

    // Data input interface
    output wire                     r_flag,      // Signal to read one line of data
    output wire                     fifo_ren,    // FIFO read enable
    input wire  [FDMA_WID - 1:0]    din,         // Input data from FDMA

    // EPD display driver signals
    output wire                     EPD_SKV,
    output wire                     EPD_SPV,
    output wire                     EPD_XCL,
    output wire                     EPD_XLE,
    output wire                     EPD_XSTL,
    output wire [EPD_WID -1:0]      EPD_DOUT     // Output pixel data
    );

    // Sync the start flag from system clock to EPD clock domain
    wire s_flag_t;

    sync_h2lck sync_s_flag (
        .in_clk    (clk),
        .out_clk   (epd_clk),
        .rst_n     (rst_n),
        .level_in  (s_flag),
        .pulse_out (s_flag_t)
    );

    reg [31:0] DELAY_CNT;

    initial begin
        // Calculate frame delay count: EPD_FREQ * 500 * tFdly (convert ms to cycles)
        DELAY_CNT = (EPD_FREQ * 32'd500) * tFdly;
    end

    wire fend_flag;      // Frame end flag from frame_ctrl
    reg sf_flag;         // Start-of-frame trigger
    reg [1:0] MGR_STATE; // State machine register
    reg [31:0] delay_cnt;// Delay counter for inter-frame delay

    // State definitions
    localparam MGR_IDEL   = 2'd0; // Idle state
    localparam MGR_STATE1 = 2'd1; // Start frame state
    localparam MGR_STATE2 = 2'd2; // Wait for frame completion
    localparam MGR_STATE3 = 2'd3; // Inter-frame delay

    always @(posedge epd_clk or negedge rst_n) begin
        if (!rst_n) begin
            // Reset all state variables
            MGR_STATE <= 0;
            period_cnt <= 0;
            delay_cnt <= 0;
            sf_flag <= 0;
            d_busy <= 0;
            d_fflag <= 0;
        end
        else begin
            case (MGR_STATE)
                MGR_IDEL: begin  // Wait for start trigger
                    d_fflag <= 0;
                    if (s_flag_t) begin
                        d_busy <= 1;
                        MGR_STATE <= MGR_STATE1;
                    end else begin
                        d_busy <= 0;
                    end
                end

                MGR_STATE1: begin  // Initiate a new frame
                    if (period_cnt < PERIOD_CNT) begin
                        period_cnt <= period_cnt + 1;
                        MGR_STATE <= MGR_STATE2;
                        sf_flag <= 1;  // Trigger frame start
                    end else begin
                        period_cnt <= 0;
                        d_fflag <= 1; // Indicate refresh complete
                        MGR_STATE <= MGR_IDEL;
                    end
                end

                MGR_STATE2: begin  // Wait for frame end signal
                    if (fend_flag) begin
                        MGR_STATE <= MGR_STATE3;
                    end else begin
                        sf_flag <= 0;
                    end
                end

                MGR_STATE3: begin  // Delay between frames
                    if (delay_cnt < DELAY_CNT) begin
                        delay_cnt <= delay_cnt + 1;
                    end else begin
                        delay_cnt <= 0;
                        MGR_STATE <= MGR_STATE1; // Start next frame
                    end
                end

                default: MGR_STATE <= MGR_IDEL;
            endcase
        end
    end

    // Frame control handles timing and signaling for EPD
    frame_ctrl #(
        .EPD_WID(EPD_WID),
        .EPD_FREQ(EPD_FREQ),
        .EPD_H(EPD_H),
        .EPD_V(EPD_V),
        .tLEdly(tLEdly),
        .tLEw(tLEw),
        .tLEoff(tLEoff)
    ) frame_ctrl (
        .rst_n    (rst_n),
        .epd_clk  (epd_clk),
        .s_flag   (sf_flag),    // Start frame
        .SKV      (EPD_SKV),
        .SPV      (EPD_SPV),
        .XCL      (EPD_XCL),
        .XLE      (EPD_XLE),
        .XSTL     (EPD_XSTL),
        .r_flag   (r_flag),     // Signal to read a row
        .end_flag (fend_flag)   // Frame complete
    );

    // Data manager converts input FDMA data to EPD output format
    wire [EPD_WID - 1:0] DOUT;

    data_mgr #(
        .IN_WID(FDMA_WID),
        .OUT_WID(EPD_WID)
    ) data_mgr (
        .clk      (epd_clk),
        .rst_n    (rst_n),
        .fifo_ren (fifo_ren),
        .din      (din),
        .data_ren (~EPD_XSTL),
        .dout     (DOUT)
    );

    // Reorder bits for EPD output (likely for alignment or scan direction)
    genvar i;
    generate
        for (i = 0; i < EPD_WID - 1; i = i + 2) begin
            assign EPD_DOUT[i + 1 : i] = DOUT[EPD_WID - 1 - i : EPD_WID - 2 - i];
        end
    endgenerate

endmodule

module sync_h2lck (
    input wire  in_clk,     // Source clock domain
    input wire  out_clk,    // Destination clock domain
    input wire  rst_n,      // Active-low reset
    input wire  level_in,   // Input pulse
    output wire pulse_out   // Output synchronized pulse
    );

    // Xilinx primitive for safe clock domain crossing of pulse signals
    xpm_cdc_pulse #(
        .DEST_SYNC_FF(10),
        .INIT_SYNC_FF(1),
        .REG_OUTPUT(1),
        .RST_USED(1),
        .SIM_ASSERT_CHK(0)
    ) xpm_cdc_pulse (
        .src_clk(in_clk),
        .src_rst(~rst_n),
        .src_pulse(level_in),
        .dest_clk(out_clk),
        .dest_rst(0),
        .dest_pulse(pulse_out)
    );

endmodule
