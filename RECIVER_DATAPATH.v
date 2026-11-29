`include "rx_sipo.v"
`include "rx_start.v"
`include "rx_parity_checker.v"
`include "rx_stop.v"

module datapath(
    input clk,rst,rx_in,baud_tick,shift,load,check_stop,
    output start_valid,parity_error,stop_error,
    output [7:0]data_out
  );

  wire [7:0]sipo_data;

  start inst_start(.clk(clk),.rst(rst),.baud_tick(baud_tick),.rx_in(rx_in),.start_valid(start_valid));

  sipo inst_sipo(.clk(clk),.rst(rst),.rx_in(rx_in),.shift(shift),.sipo_out(sipo_data));

  parity inst_parity(.clk(clk),.rst(rst),.load(load),.rx_in(rx_in),.data(sipo_data),.parity_error(parity_error));

  stop inst_stop(.clk(clk),.rst(rst),.check_stop(check_stop),.rx_in(rx_in),.stop_error(stop_error));

  assign data_out=sipo_data;

endmodule

