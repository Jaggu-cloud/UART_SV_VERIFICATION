`include "rx_baud_gen.v"
`include "rx_datapath.v"
`include "rx_controlpath.v"

module rx_top(
    input clk,rst,rx_in,
    output stop_error,parity_error,rx_busy,
    output [7:0]data_out
  );

  wire shift,load,baud_tick,check_stop,start_valid;

  baudgen_rx #(.clk_freq(50_000_000),.baud(115200)) baud(.clk(clk),.rst(rst),.baud_tick(baud_tick));
  
  datapath data(.clk(clk),.rst(rst),.rx_in(rx_in),.baud_tick(baud_tick),.shift(shift),.load(load),.check_stop(check_stop),.
  start_valid(start_valid),.parity_error(parity_error),.stop_error(stop_error),.data_out(data_out));

  controlpath control(.clk(clk),.rst(rst),.baud_tick(baud_tick),.start_valid(start_valid),.shift(shift),.load(load),.rx_busy(rx_busy),.check_stop(check_stop));

endmodule

