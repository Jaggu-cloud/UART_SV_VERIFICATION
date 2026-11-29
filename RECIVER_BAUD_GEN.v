module baudgen_rx #(
    parameter clk_freq=50_000_000,
    parameter baud=115200
  )(
    input clk,rst,
    output reg baud_tick
  );
  localparam baud_div=clk_freq/(16*baud);
  localparam width=$clog2(baud_div);

  reg [width-1:0]count;

  always @(posedge clk or posedge rst)begin
    if(rst)begin
      count<=0;
      baud_tick<=0;
    end
    
    else if(count==baud_div-1)begin
      count<=0;
      baud_tick<=1;
    end

    else begin
      count<=count+1;
      baud_tick<=0;
    end
  end
endmodule


