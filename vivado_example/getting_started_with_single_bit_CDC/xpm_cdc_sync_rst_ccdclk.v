module ccdclk (
input wire clk, // 27 MHz input clock
input wire rst, // Asynchronous reset input
output wire clk_2x, // 54 MHz output clock (2x of input)
output wire rst_2x, // Synchronized reset for clk_2x domain
output wire clk_4x, // 108 MHz output clock (4x of input)
output wire rst_4x, // Synchronized reset for clk_4x domain
output wire locked // PLL lock indicator
);

// Internal wires
wire clkfbout; // Raw PLL feedback clock
wire clkout0; // Raw 108 MHz clock from PLL
wire clkout1; // Raw 54 MHz clock from PLL
wire clkfbout_buf; // Buffered feedback clock (fed back to PLL)
wire mmcm_locked; // PLL lock status signal

// Instantiate PLL (PLLE2_ADV) to generate clk_2x and clk_4x
// PLL Input: 27 MHz → Multiply by 32 → 864 MHz VCO
// CLKOUT0 = 864 / 8 = 108 MHz (clk_4x)
// CLKOUT1 = 864 / 16 = 54 MHz (clk_2x)
PLLE2_ADV #(
.BANDWIDTH ("OPTIMIZED"),
.CLKFBOUT_MULT (32.000), // VCO = 27 * 32 = 864 MHz
.CLKFBOUT_PHASE (0.000),
.CLKIN1_PERIOD (37.04), // 1 / 27 MHz
.CLKOUT0_DIVIDE (8.000), // 864 / 8 = 108 MHz
.CLKOUT0_PHASE (0.000),
.CLKOUT0_DUTY_CYCLE (0.500),
.CLKOUT1_DIVIDE (16.000), // 864 / 16 = 54 MHz
.CLKOUT1_PHASE (90.000),
.CLKOUT1_DUTY_CYCLE (0.500),
.COMPENSATION ("ZHOLD"),
.DIVCLK_DIVIDE (1),
.REF_JITTER1 (0.05),
.STARTUP_WAIT ("FALSE")
) mmcm_adv_inst (
// PLL Outputs
.CLKFBOUT (clkfbout),
.CLKOUT0 (clkout0),
.CLKOUT1 (clkout1),
.CLKOUT2 (),
.CLKOUT3 (),
.CLKOUT4 (),
.CLKOUT5 (),
// PLL Inputs
.CLKFBIN (clkfbout_buf), // Feedback from BUFG
.CLKIN1 (clk), // 27 MHz input
.CLKIN2 (1'b0),
.CLKINSEL (1'b1), // Always select CLKIN1
// Dynamic reconfig (unused)
.DADDR (7'h0),
.DCLK (1'b0),
.DEN (1'b0),
.DI (16'h0),
.DO (),
.DRDY (),
.DWE (1'b0),
// Status and control
.LOCKED (mmcm_locked), // High when PLL is locked
.PWRDWN (1'b0),
.RST (rst) // Asynchronous reset to PLL
);

// Drive external lock status output
assign locked = mmcm_locked;

// Buffer the feedback clock to match routing delay and close PLL loop
BUFG clkfb_buf (
.I(clkfbout),
.O(clkfbout_buf)
);

// Buffer 108 MHz clock output (clk_4x) for global clock distribution
BUFG clkout0_buf (
.I(clkout0),
.O(clk_4x)
);

// Buffer 54 MHz clock output (clk_2x) for global clock distribution
BUFG clkout1_buf (
.I(clkout1),
.O(clk_2x)
);

// Synchronize reset deassertion to clk_2x domain
// Ensures rst_2x is stable and glitch-free after PLL locks

xpm_cdc_sync_rst #(
.DEST_SYNC_FF(2), // 2-stage synchronizer
.INIT(1'b1), // Reset is high at start
.RST_ACTIVE_HIGH(1) // Reset is active high
) rst_2x_sync (
.dest_clk(clk_2x),
.src_rst(!mmcm_locked),
.dest_rst(rst_2x)
);

// Synchronize reset deassertion to clk_4x domain
// Ensures rst_4x is stable and glitch-free after PLL locks
xpm_cdc_sync_rst #(
.DEST_SYNC_FF (2), // Number of flip-flops in the sync chain
.INIT (1'b1), // Reset output is initially asserted
.RST_ACTIVE_HIGH (1) // Active-high reset
) rst_4x_sync (
.dest_clk(clk_4x),
.src_rst(!mmcm_locked), // Reset asserted when PLL is not locked
.dest_rst(rst_4x)
);


endmodule
