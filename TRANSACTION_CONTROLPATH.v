module uart_controlpath(
    input clk,rst,baud_tick,tx_start,
    output reg load,shift,tx_busy,
    output reg[1:0]mux_select
  );

  reg [3:0]bit_count;
  parameter idle =3'b000, start=3'b001, data=3'b010, parity=3'b011, stop=3'b100;

  reg [2:0]present_state,next_state;

  always @ (posedge clk or posedge rst)begin
    if(rst)
      present_state<=idle;
    else
      present_state<=next_state;
  end
  
  always @(*)begin
    case(present_state)
      idle:begin if(tx_start)
      next_state=start;
      else 
        next_state=idle;
       end
      start:begin if(baud_tick)
       next_state=data;
      else 
       next_state=start;
       end

      data:begin if(baud_tick && bit_count==7)
       next_state=parity;
       else
         next_state=data;
      end

      parity:begin if(baud_tick)
       next_state=stop;
       else
         next_state=parity;
      end

      stop:begin if(baud_tick)
       next_state=idle;
        else 
          next_state=stop;
      end
    endcase
  end

  always @ (posedge clk or posedge rst)begin
    if(rst)
      bit_count<=0;

    else if(baud_tick && bit_count<7 && present_state==data)
      bit_count<=bit_count+1;

    else if(present_state!=data)
      bit_count<=0;
  end

 always @(*)begin
   load=0;
   mux_select=2'b11;
   shift=0;
   tx_busy=0;

   case(present_state)
     idle:begin mux_select=2'b11;
     load=0;
     shift=0;
     tx_busy=0;
    end

    start:begin mux_select=2'b00;
    load=baud_tick;
    shift=0;
    tx_busy=1;
    end

    data:begin mux_select=2'b01;
    load=0;
    shift = baud_tick && (bit_count < 7);
    tx_busy=1;
    end

    parity:begin mux_select=2'b10;
    load=0;
    shift=0;
    tx_busy=1;
    end

    stop:begin mux_select=2'b11;
    load=0;
    shift=0;
    tx_busy=1;
    end

  endcase
end
endmodule

