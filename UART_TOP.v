`include "tx_top.v"
`include "rx_top.v"

module uart_top(
    input clk1,clk2,rst,
    input [7:0]data_in,
    input start,
    output stop_error,parity_error,rx_busy,
    output tx_busy,
    output [7:0]data_out
  );

  wire t_r;

  tx_top top(.clk(clk1),.rst(rst),.start(start),.data_in(data_in),.tx_out(t_r),.tx_busy(tx_busy));

  rx_top rxtop(.clk(clk2),.rst(rst),.rx_in(t_r),.stop_error(stop_error),.parity_error(parity_error),.rx_busy(rx_busy),.data_out(data_out));

endmodule

