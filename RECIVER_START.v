module start(
  input clk, rst, baud_tick, rx_in,
  output reg start_valid
);

  reg busy;
  reg [3:0] count;
  reg rx_d;

  wire falling_edge = rx_d & ~rx_in;

  always @(posedge clk or posedge rst) begin
    if (rst)
      rx_d <= 1'b1;
    else if (baud_tick)
      rx_d <= rx_in;
  end

  always @(posedge clk or posedge rst) begin
    if (rst) begin
      count <= 0;
      busy <= 0;
      start_valid <= 0;
    end
    else if (baud_tick) begin
      start_valid <= 0;

      if (!busy) begin
        if (falling_edge) begin
          busy <= 1;
          count <= 0;
        end
      end
      else begin
        if (count == 7) begin
          if (rx_in == 0)
            start_valid <= 1;

          busy <= 0;
          count <= 0;
        end
        else begin
          count <= count + 1'b1;
        end
      end
    end
  end

endmodule
