`include "tx_datapath.v"
`include "tx_baud_gen.v"
`include "tx_controlpath.v"

module tx_top(
    input clk,rst,start,
    input [7:0]data_in,
    output  tx_out,
    output tx_busy
  );

  wire shift,load,baud_tick;
  wire [1:0]mux_select;

  baudgen #(.clk_freq(100_000_000),.baud(115200)) u_baud(.clk(clk),.rst(rst),.baud_tick(baud_tick));

  uart_datapath u_data(.clk(clk),.rst(rst),.shift(shift),.load(load),.mux_select(mux_select),.data_in(data_in),.tx_out(tx_out));
  
  uart_controlpath u_ctrl(.clk(clk),.rst(rst),.baud_tick(baud_tick),.tx_start(start),.load(load),.shift(shift),.tx_busy(tx_busy),.mux_select(mux_select));

endmodule

