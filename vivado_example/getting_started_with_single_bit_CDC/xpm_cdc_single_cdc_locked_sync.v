CDC Single Used Case I :

/*
+------------------+ +---------------------+
| sys_clk (200M) | ---> | FSM / Control Logic |
+------------------+ +---------------------+
^ |
| uses locked signal |
| v
+----------------+ +------------------------+
| CDC: xpm_cdc | <-------| locked (from MMCM) |
| single | +------------------------+
+----------------+
|
v
+------------------------------------+
| MMCM |
| - Generates pix_clk |
| - Outputs locked |
+------------------------------------+
|
v pix_clk
+---------------------+ +-------------------------+
| Pixel Pipeline | ---> | Video Timing Generator |
+---------------------+ | (HSYNC / VSYNC) |
+-------------------------+
|
v
+-----------------------+
| HDMI / DVI PHY |
| Sends data to display |
+-----------------------+



*/





module cdc_locked_sync (
input wire clk200, // Destination clock domain
input wire locked_pixclk, // Source signal (from pixel clock domain)
output wire locked_clk200 // Synchronized signal
);



// CDC Primitive to safely move `locked_pixclk` into `clk200` domain
xpm_cdc_single #(
.DEST_SYNC_FF (4), // Number of sync stages
.INIT_SYNC_FF (0), // 0 = no reset value in sim
.SIM_ASSERT_CHK (0), // Disable sim warnings
.SRC_INPUT_REG (0) // Do not register input in source domain
) u_locked_sync (
.src_clk (1'b0), // Unused since SRC_INPUT_REG=0
.src_in (locked_pixclk), // Signal from pix_clk domain
.dest_clk (clk200), // Destination clock
.dest_out (locked_clk200) // Synchronized output
);



endmodule

CDC Single Used Case II :

// Example behavior
// noisy_in: 0---1-0-1-1-0-1-1-1-1-1-1-1-1-1 (bouncing then stable high)
// out_sync: (synchronized version of noisy_in)
// out_sync_1: (previous state of out_sync)
// delay_tc: (starts counting after bouncing stops)
// filtered_out: (updates to '1' after 15 ms of stable high)

module debouncer
(
input wire clk,
input wire rstn,
input wire noisy_in,
output reg filtered_out
);

localparam DELAY_MS = CLK_HZ / 1000;

wire out_sync;
reg out_sync_1 = IDLE_STATE;
reg [31:0] delay_tc = 32'd0;

// Synchronizer: CDC primitive
xpm_cdc_single #
(
.DEST_SYNC_FF (3), // Number of sync stages: 3
.INIT_SYNC_FF (0), // 0 = no init value, 1 = init to zero in sim
.SIM_ASSERT_CHK (0), // Disable sim warnings
.SRC_INPUT_REG (0) // Do not register source input
)
xpm_cdc_single_inst
(
.src_clk (1'b0), // Not used (SRC_INPUT_REG = 0)
.dest_clk (clk), // Destination clock
.src_in (noisy_in), // Input to synchronize
.dest_out (out_sync) // Synchronized output
);

// Debounce logic
always @(posedge clk) begin
if (~rstn) begin
filtered_out <= 1'b0;
out_sync_1 <= 1'b0;
delay_tc <= 32'd0;
end else begin
out_sync_1 <= out_sync;

if (out_sync != out_sync_1) begin
delay_tc <= 32'd0; // Reset timer if signal changes
end else begin
if (delay_tc == (15 * DELAY_MS)) begin
filtered_out <= out_sync_1; // Update output when stable
end else begin
delay_tc <= delay_tc + 1'b1; // Increment timer
end
end
end
end

endmodule
