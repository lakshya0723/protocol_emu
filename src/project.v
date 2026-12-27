`default_nettype none

module tt_um_example (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
  // 50 MHz / 115200 baud = 434 clocks per bit
  localparam [8:0] LAST_TICK = 9'd433;
  // Sent from bit 0 upward: 10 idle bits, start (0), 'A', stop (1)
  localparam [19:0] FRAME = {1'b1, 8'h41, 1'b0, 10'h3FF};

  reg [8:0] timer;
  reg [4:0] index;

  always @(posedge clk) begin
    if (!rst_n) begin
      timer <= 0;
      index <= 0;
    end else if (timer == LAST_TICK) begin
      timer <= 0;
      index <= (index == 5'd19) ? 5'd0 : index + 5'd1;
    end else begin
      timer <= timer + 9'd1;
    end
  end

  assign uo_out  = {7'b0, FRAME[index]};
  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  wire _unused = &{ena, ui_in, uio_in, 1'b0};
endmodule