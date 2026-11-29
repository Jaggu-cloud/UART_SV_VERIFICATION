module stop(
    input clk,rst,check_stop,rx_in,
    output reg stop_error
  );
  always@(posedge clk or posedge rst)begin
    if(rst)
      stop_error<=0;
    else if(check_stop)
      stop_error<=~rx_in;
    else
      stop_error<=0;
  end
endmodule

