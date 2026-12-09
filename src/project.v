/*
 * Copyright (c) 2026 Axiom 1 Technology, LLC
 * SPDX-License-Identifier: Apache-2.0
 *
 * ONE CPU 1.1 potential-difference walks.
 * The difference of the two incoming bytes is the cycle.
 * A template edge with no new difference does not push the held place.
 * No memory macro. The frame is the hold.
 */
`default_nettype none

module tt_um_jlnuijens_one11_pdwalk (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
  function automatic [8:0] wsum;
    input [7:0] b;
    integer i;
    begin
      wsum = 9'd0;
      for (i = 0; i < 8; i = i + 1)
        if (b[i]) wsum = wsum + (9'd1 << i);
    end
  endfunction

  wire [7:0] pos = uio_in;
  wire [7:0] neg = ui_in;
  wire [8:0] pos_w = wsum(pos);
  wire [8:0] neg_w = wsum(neg);
  wire signed [9:0] diff = $signed({1'b0, pos_w}) - $signed({1'b0, neg_w});

  reg signed [9:0] diff_h;
  reg [7:0] ui_h;
  reg [7:0] uio_h;

  wire step = (diff != diff_h);
  wire fire_now = ui_in[0] & ~ui_h[0];
  wire [1:0] map = ui_in[4:3];
  wire [2:0] rsel = ui_in[7:5];
  wire [7:0] byte_in = uio_in;

  reg        busy;
  reg        got;
  reg        tx;
  reg        mosi;
  reg        sclk;
  reg        csn;
  reg        scl;
  reg        sda_oe;
  reg        sda_lvl;
  reg        tck;
  reg        tms;
  reg        tdi;
  reg        dp;
  reg        dm;
  reg [3:0]  phase;
  reg [9:0]  frame;
  reg [1:0]  kind;
  reg [2:0]  hook;
  reg        nrzi;

  wire [7:0] base_b [0:31];
  genvar k;
  generate
    for (k = 0; k < 32; k = k + 1) begin : bases
      assign base_b[k] = pos + k[7:0];
    end
  endgenerate

  wire [7:0] base_mix =
      base_b[0]  ^ base_b[1]  ^ base_b[2]  ^ base_b[3]  ^
      base_b[4]  ^ base_b[5]  ^ base_b[6]  ^ base_b[7]  ^
      base_b[8]  ^ base_b[9]  ^ base_b[10] ^ base_b[11] ^
      base_b[12] ^ base_b[13] ^ base_b[14] ^ base_b[15] ^
      base_b[16] ^ base_b[17] ^ base_b[18] ^ base_b[19] ^
      base_b[20] ^ base_b[21] ^ base_b[22] ^ base_b[23] ^
      base_b[24] ^ base_b[25] ^ base_b[26] ^ base_b[27] ^
      base_b[28] ^ base_b[29] ^ base_b[30] ^ base_b[31];

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      diff_h  <= 10'sd0;
      ui_h    <= 8'd0;
      uio_h   <= 8'd0;
      busy    <= 1'b0;
      got     <= 1'b0;
      tx      <= 1'b1;
      mosi    <= 1'b0;
      sclk    <= 1'b0;
      csn     <= 1'b1;
      scl     <= 1'b1;
      sda_oe  <= 1'b0;
      sda_lvl <= 1'b1;
      tck     <= 1'b0;
      tms     <= 1'b0;
      tdi     <= 1'b0;
      dp      <= 1'b0;
      dm      <= 1'b1;
      phase   <= 4'd0;
      frame   <= 10'h3FF;
      kind    <= 2'd0;
      hook    <= 3'd0;
      nrzi    <= 1'b1;
    end else if (step) begin
      diff_h <= diff;
      ui_h   <= ui_in;
      uio_h  <= uio_in;
      if (fire_now && !busy) begin
        got   <= 1'b0;
        busy  <= 1'b1;
        phase <= 4'd0;
        kind  <= map;
        hook  <= rsel;
        case (map)
          2'd0: begin
            frame <= {1'b1, byte_in, 1'b0};
            tx    <= 1'b0;
          end
          2'd1: begin
            frame <= {2'b00, byte_in};
            csn   <= 1'b0;
            sclk  <= 1'b1;
            mosi  <= byte_in[7];
          end
          2'd2: begin
            frame   <= {2'b00, byte_in};
            scl     <= 1'b1;
            sda_oe  <= 1'b1;
            sda_lvl <= 1'b0;
          end
          default: begin
            frame <= {2'b00, byte_in};
            tdi   <= byte_in[0];
            tck   <= 1'b1;
            tms   <= 1'b0;
            dp    <= byte_in[0];
            dm    <= ~byte_in[0];
            nrzi  <= byte_in[0] ? nrzi : ~nrzi;
          end
        endcase
      end else if (busy) begin
        case (kind)
          2'd0: begin
            if (phase == 4'd9) begin
              tx    <= 1'b1;
              busy  <= 1'b0;
              phase <= 4'd0;
            end else if (phase == 4'd8) begin
              tx    <= frame[9];
              got   <= 1'b1;
              phase <= 4'd9;
            end else begin
              tx    <= frame[phase + 4'd1];
              phase <= phase + 4'd1;
            end
          end
          2'd1: begin
            if (phase == 4'd7) begin
              csn   <= 1'b1;
              sclk  <= 1'b0;
              busy  <= 1'b0;
              phase <= 4'd0;
            end else if (phase == 4'd6) begin
              mosi  <= frame[0];
              sclk  <= 1'b1;
              got   <= 1'b1;
              phase <= 4'd7;
            end else begin
              mosi  <= frame[6 - phase];
              sclk  <= 1'b1;
              phase <= phase + 4'd1;
            end
          end
          2'd2: begin
            if (phase == 4'd8) begin
              sda_oe  <= 1'b0;
              sda_lvl <= 1'b1;
              scl     <= 1'b1;
              busy    <= 1'b0;
              phase   <= 4'd0;
            end else begin
              sda_oe  <= 1'b1;
              sda_lvl <= frame[7 - phase];
              scl     <= 1'b1;
              if (phase == 4'd7) got <= 1'b1;
              phase   <= phase + 4'd1;
            end
          end
          default: begin
            if (phase == 4'd7) begin
              busy  <= 1'b0;
              got   <= 1'b1;
              tck   <= 1'b0;
              tms   <= 1'b1;
              phase <= 4'd0;
            end else begin
              phase <= phase + 4'd1;
              tdi   <= frame[phase + 4'd1];
              tck   <= 1'b1;
              tms   <= 1'b0;
              dp    <= frame[phase + 4'd1];
              dm    <= ~frame[phase + 4'd1];
              if (hook == 3'd5 || hook == 3'd7)
                nrzi <= frame[phase + 4'd1] ? nrzi : ~nrzi;
            end
          end
        endcase
      end
    end
  end

  wire uart_on = busy && (kind == 2'd0);
  wire spi_on  = busy && (kind == 2'd1);
  wire i2c_on  = busy && (kind == 2'd2);
  wire hook_on = busy && (kind == 2'd3);
  wire usb_on  = hook_on && ((hook == 3'd5) || (hook == 3'd7));

  wire [7:0] walk_out = {
    usb_on ? nrzi : (hook_on ? dp : (i2c_on ? sda_lvl : diff[7])),
    hook_on ? tms : (spi_on ? csn : (i2c_on ? scl : diff[6])),
    hook_on ? tck : (spi_on ? sclk : diff[5]),
    (spi_on || hook_on) ? (spi_on ? mosi : tdi) : (i2c_on ? sda_oe : diff[4]),
    got,
    ena,
    busy,
    uart_on ? tx : (spi_on ? mosi : diff[0])
  };

  assign uo_out  = (ena && rst_n) ? walk_out : 8'd0;
  assign uio_out = (ena && rst_n) ? base_mix : 8'd0;
  assign uio_oe  = 8'h00;

  wire _unused = &{dm, sda_oe, 1'b0};
endmodule

`default_nettype wire
