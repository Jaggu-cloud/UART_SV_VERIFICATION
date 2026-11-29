module controlpath(
    input clk,rst,baud_tick,start_valid,
    output reg shift,load,rx_busy,check_stop
  );

  reg[3:0]count;
  reg[2:0]bit_count;
  reg [2:0]state,next_state;
  wire sample_done;
  //reg sample_done;

  parameter idle=3'b000,/*start=3'b001,*/data=3'b010,parity=3'b011,stop=3'b100;

  always @(posedge clk or posedge rst)begin
    if(rst)
      state<=idle;
    else
      state<=next_state;
  end
 always @(posedge clk or posedge rst) begin
    if (rst)
        count <= 0;
    else if (start_valid)
        count <= 0;
    else if (baud_tick) begin
        if (count == 15)
            count <= 0;
        else
            count <= count + 1'b1;
    end
end


    assign sample_done=baud_tick && (count==7);

   //bit counter increment
  always @(posedge clk or posedge rst)begin
        if (rst)
            bit_count<= 0;
        else if (state == data && sample_done) begin
            if (bit_count == 7)
                bit_count <= 0;
            else
                bit_count <= bit_count+ 1;
        end
        else if (state ==idle)
            bit_count<= 0;
  end

  //next state logic
  always @(*) begin
        case (state)
            idle:   next_state = start_valid                    ? data  : idle;
        //    start:  next_state = sample_done                    ? data   : start;
            data:   next_state = (sample_done && bit_count == 7)  ? parity : data;
            parity: next_state = sample_done                    ? stop   : parity;
            stop:   next_state = sample_done                    ? idle   : stop;
            default: next_state = idle;
        endcase
    end

    //output logic

    always @(*)begin
      shift=0;
      rx_busy=1;
      load=0;
      check_stop=0;

      case(state)
        idle:begin
          rx_busy=0;
        end
        data:begin
          if(sample_done)
            shift=1;
        end
        parity:begin
          if(sample_done)
            load=1;
        end
        stop:begin
          if(sample_done)
            check_stop=1;
        end
      endcase
    end
  endmodule

