module dut #(
  parameter int ADDRESS_WIDTH = 32,
  parameter int DQ_WDITH = 8
)(
  // System Signals
  input  wire                       clk,
  input  wire                       reset_n, 
 
  // Control signals
  input  wire                       valid,
  output reg                       ready,

  // Data signals
  input  wire   [ADDRESS_WIDTH-1:0] src0,
  input  wire   [ADDRESS_WIDTH-1:0] src1,
  input  wire   [ADDRESS_WIDTH-1:0] dst,

  // SDR memory interface
  output reg   [1:0]               CMD,  // 2'b00=IDLE, 2'b01=READ, 2'b10=WRITE
  output reg   [ADDRESS_WIDTH-1:0] addr,
  input  reg signed  [DQ_WDITH-1:0] dout,
  output reg signed [DQ_WDITH-1:0]  din,
  output reg                       oe

);


localparam [1:0]
STATE_WAIT = 2'b00,
STATE_READY = 2'b01,
STATE_LOAD_COUNTER = 2'b10,
STATE_EXECUTE = 2'b11;

reg [1:0] curr_state;
reg [1:0] ns_state;

reg [5:0] counter;
reg [5:0] ns_counter;


reg [ADDRESS_WIDTH-1:0] addr_dst;
reg [ADDRESS_WIDTH-1:0] ns_addr_dst;
reg [ADDRESS_WIDTH-1:0] addr_src0;
reg [ADDRESS_WIDTH-1:0] ns_addr_src0;
reg [ADDRESS_WIDTH-1:0] addr_src1;
reg [ADDRESS_WIDTH-1:0] ns_addr_src1; 



reg signed [7:0][DQ_WDITH-1:0] value_src0;
reg signed [7:0][DQ_WDITH-1:0] ns_value_src0;

reg signed [7:0][DQ_WDITH-1:0] value_dst;
reg signed [7:0][DQ_WDITH-1:0] ns_value_dst;
reg signed [8:0] temp;


/* SEQUENTIAL LOGIC */
always@(posedge clk or negedge reset_n) begin 
  
  if(reset_n == 1'b0) begin
    curr_state <= STATE_WAIT;
  end
  
  else begin
    curr_state <= ns_state;
  end 

end


/* COMBINATIONAL LOGIC */

always@(*) begin

  casex(curr_state)

      STATE_WAIT : begin 
                  addr = 32'h0;
                  ready = 1'b1; 
                  CMD = 2'b00; // IDLE 
                  oe = 1'b0;
                  ns_state = ((valid == 1'b1) && (ready == 1'b1)) ? (STATE_READY) : (STATE_WAIT);   
      end

      STATE_READY : begin 
                        addr = 32'h0;
                        ready = 1'b0;
                        ns_state = STATE_LOAD_COUNTER;
                        CMD = 2'b00; // IDLE 
                        oe = 1'b0; 
      end

      STATE_LOAD_COUNTER : begin 
                          addr = 32'h0;
                          ready = 1'b0;
                          CMD = 2'b00; // IDLE
                          oe = 1'b0; 
                          ns_state = STATE_EXECUTE;
      end

      STATE_EXECUTE : begin 
                        ready = 1'b0;

                        if ( counter == 6'd0 ) begin 
                              addr = addr_src0;
                              CMD = 2'b01; // READ 
                              // oe = 1'b0;
                              $display("Time=%0t | counter=%0d | addr=%h | cmd=%b | oe=%b", $time, counter, addr, CMD, oe);
                        end 
                        else if ( counter == 6'd8) begin 
                              addr = addr_src1;
                              CMD = 2'b01; // READ 
                              // oe = 1'b0;
                              $display("Time=%0t | counter=%0d | addr=%h | cmd=%b | oe=%b", $time, counter, addr, CMD, oe);
                        end 
                        else if ( counter == 6'd17) begin 
                              addr = addr_dst;
                              CMD = 2'b10; // WRITE
                              // oe = 1'b0;
                              $display("Time=%0t | counter=%0d | addr=%h | cmd=%b | oe=%b", $time, counter, addr, CMD, oe);
                        end 
                        else begin 
                              addr = 32'h0; 
                              CMD = 2'b00; // IDLE 
                              // oe = 1'b0;
                              $display("Time=%0t | counter=%0d | addr=%h | cmd=%b | oe=%b", $time, counter, addr, CMD, oe);
                        end 
                        
                        
                        if ( counter >= 6'd22 && counter <= 6'd29) begin 
                              oe = 1'b1;
                        end else begin 
                              oe = 1'b0; 
                        end 
                        ns_state = ((counter == 6'd29)) ? (STATE_WAIT) : (STATE_EXECUTE);  
      end
      
      default : ns_state = STATE_WAIT;
  endcase 
end 



// -------------------------------------------
//              ADDRESS DATAPATH  
// -------------------------------------------

/* SEQUENTIAL LOGIC */
always@(posedge clk or negedge reset_n) begin 
      if (reset_n == 0) begin
            addr_dst <= 32'h0;
            addr_src0 <= 32'h0;
            addr_src1 <= 32'h0;

      end 

      else begin 
            addr_dst <= ns_addr_dst;
            addr_src0 <= ns_addr_src0;
            addr_src1 <= ns_addr_src1;   
      end 
end 

/* COMBINATIONAL LOGIC */
always@(*) begin 
      if ((ready == 1'b1) && (valid == 1'b1) && (curr_state == STATE_WAIT)) begin 
              ns_addr_dst = dst;
              ns_addr_src0 = src0;
              ns_addr_src1 = src1;
       end 

      else begin 
        ns_addr_dst = addr_dst;
        ns_addr_src0 = addr_src0;
        ns_addr_src1 = addr_src1;
      end
end 


// -------------------------------------------
//              SRC0 VALUE DATAPATH  
// -------------------------------------------


/* SEQUENTIAL LOGIC */

always@(posedge clk or negedge reset_n) begin 

      if(reset_n == 0)begin 
            value_src0[0] <= 8'h0;
            value_src0[1] <= 8'h0;
            value_src0[2] <= 8'h0;
            value_src0[3] <= 8'h0;
            value_src0[4] <= 8'h0;
            value_src0[5] <= 8'h0;
            value_src0[6] <= 8'h0;
            value_src0[7] <= 8'h0;

      end 

      else begin 
            value_src0[0] <= ns_value_src0[0];
            value_src0[1] <= ns_value_src0[1];
            value_src0[2] <= ns_value_src0[2];
            value_src0[3] <= ns_value_src0[3];
            value_src0[4] <= ns_value_src0[4];
            value_src0[5] <= ns_value_src0[5];
            value_src0[6] <= ns_value_src0[6];
            value_src0[7] <= ns_value_src0[7];
      end 
      
end 

/* COMBINATIONAL LOGIC */

always@(*) begin 

      if (counter == 6'd6) begin 
            ns_value_src0[0] = dout; 
            ns_value_src0[1] = value_src0[1]; 
            ns_value_src0[2] = value_src0[2]; 
            ns_value_src0[3] = value_src0[3]; 
            ns_value_src0[4] = value_src0[4]; 
            ns_value_src0[5] = value_src0[5]; 
            ns_value_src0[6] = value_src0[6]; 
            ns_value_src0[7] = value_src0[7]; 

      end 
      else if ( counter == 6'd7) begin 
            ns_value_src0[0] = value_src0[0]; 
            ns_value_src0[1] = dout;
            ns_value_src0[2] = value_src0[2]; 
            ns_value_src0[3] = value_src0[3]; 
            ns_value_src0[4] = value_src0[4]; 
            ns_value_src0[5] = value_src0[5]; 
            ns_value_src0[6] = value_src0[6]; 
            ns_value_src0[7] = value_src0[7]; 
      end 
      else if ( counter == 6'd8) begin 
            ns_value_src0[0] = value_src0[0]; 
            ns_value_src0[1] = value_src0[1];
            ns_value_src0[2] = dout; 
            ns_value_src0[3] = value_src0[3]; 
            ns_value_src0[4] = value_src0[4]; 
            ns_value_src0[5] = value_src0[5]; 
            ns_value_src0[6] = value_src0[6]; 
            ns_value_src0[7] = value_src0[7];
      end 
      else if ( counter == 6'd9) begin 
            ns_value_src0[0] = value_src0[0]; 
            ns_value_src0[1] = value_src0[1];
            ns_value_src0[2] = value_src0[2]; 
            ns_value_src0[3] = dout; 
            ns_value_src0[4] = value_src0[4]; 
            ns_value_src0[5] = value_src0[5]; 
            ns_value_src0[6] = value_src0[6]; 
            ns_value_src0[7] = value_src0[7];
      end 
      else if ( counter == 6'd10) begin 
            ns_value_src0[0] = value_src0[0]; 
            ns_value_src0[1] = value_src0[1];
            ns_value_src0[2] = value_src0[2]; 
            ns_value_src0[3] = value_src0[3]; 
            ns_value_src0[4] = dout; 
            ns_value_src0[5] = value_src0[5]; 
            ns_value_src0[6] = value_src0[6]; 
            ns_value_src0[7] = value_src0[7];
      end 
      else if ( counter == 6'd11) begin 
            ns_value_src0[0] = value_src0[0]; 
            ns_value_src0[1] = value_src0[1];
            ns_value_src0[2] = value_src0[2]; 
            ns_value_src0[3] = value_src0[3]; 
            ns_value_src0[4] = value_src0[4]; 
            ns_value_src0[5] = dout; 
            ns_value_src0[6] = value_src0[6]; 
            ns_value_src0[7] = value_src0[7];
      end 
      else if ( counter == 6'd12) begin 
            ns_value_src0[0] = value_src0[0]; 
            ns_value_src0[1] = value_src0[1];
            ns_value_src0[2] = value_src0[2]; 
            ns_value_src0[3] = value_src0[3]; 
            ns_value_src0[4] = value_src0[4]; 
            ns_value_src0[5] = value_src0[5]; 
            ns_value_src0[6] = dout; 
            ns_value_src0[7] = value_src0[7];
      end 
      else if ( counter == 6'd13) begin 
            ns_value_src0[0] = value_src0[0]; 
            ns_value_src0[1] = value_src0[1];
            ns_value_src0[2] = value_src0[2]; 
            ns_value_src0[3] = value_src0[3]; 
            ns_value_src0[4] = value_src0[4]; 
            ns_value_src0[5] = value_src0[5]; 
            ns_value_src0[6] = value_src0[6]; 
            ns_value_src0[7] = dout;
      end 
      else begin 
            ns_value_src0[0] = value_src0[0]; 
            ns_value_src0[1] = value_src0[1];
            ns_value_src0[2] = value_src0[2]; 
            ns_value_src0[3] = value_src0[3]; 
            ns_value_src0[4] = value_src0[4]; 
            ns_value_src0[5] = value_src0[5]; 
            ns_value_src0[6] = value_src0[6]; 
            ns_value_src0[7] = value_src0[7];
      end 
end 



// -------------------------------------------
//              DST VALUE DATAPATH  
// -------------------------------------------


always@(posedge clk or negedge reset_n) begin 

      if(reset_n == 0)begin 
            value_dst[0] <= 8'h0;
            value_dst[1] <= 8'h0;
            value_dst[2] <= 8'h0;
            value_dst[3] <= 8'h0;
            value_dst[4] <= 8'h0;
            value_dst[5] <= 8'h0;
            value_dst[6] <= 8'h0;
            value_dst[7] <= 8'h0;

      end 

      else begin 
            value_dst[0] <= ns_value_dst[0];
            value_dst[1] <= ns_value_dst[1];
            value_dst[2] <= ns_value_dst[2];
            value_dst[3] <= ns_value_dst[3];
            value_dst[4] <= ns_value_dst[4];
            value_dst[5] <= ns_value_dst[5];
            value_dst[6] <= ns_value_dst[6];
            value_dst[7] <= ns_value_dst[7];
      end 
      
end 

/* COMBINATIONAL LOGIC */

always@(*) begin 

      ns_value_dst = value_dst;
      if ( counter >= 6'd14 && counter <= 6'd21 ) begin 
           temp = dout + value_src0[counter - 6'd14];
           if ( temp > 127 ) begin 
             ns_value_dst[counter - 6'd14] = 127; 
           end 
           else if ( temp < -128 ) begin 
            ns_value_dst[counter - 6'd14] = -128; 
           end 
           else begin 
            ns_value_dst[counter - 6'd14] = temp;
           end 
      end  
end 



// -------------------------------------------
//              Din DATAPATH 
// -------------------------------------------

always@(*) begin 

      if ( counter == 6'd22) begin 
            din = value_dst[0];
            $display("Time=%0t | counter=%d | din=%d", $time, counter, din);
      end 
      else if ( counter == 6'd23 ) begin 
            din = value_dst[1];
             $display("Time=%0t | counter=%d | din=%d", $time, counter, din);
      end 
      else if ( counter == 6'd24 ) begin 
            din = value_dst[2];
             $display("Time=%0t | counter=%d | din=%d", $time, counter, din);
      end 
      else if ( counter == 6'd25 ) begin 
            din = value_dst[3];
             $display("Time=%0t | counter=%d | din=%d", $time, counter, din);
      end 
      else if ( counter == 6'd26 ) begin 
            din = value_dst[4];
             $display("Time=%0t | counter=%d | din=%d", $time, counter, din);
      end 
      else if ( counter == 6'd27 ) begin 
            din = value_dst[5];
             $display("Time=%0t | counter=%d | din=%d", $time, counter, din);
      end 
      else if ( counter == 6'd28 ) begin 
            din = value_dst[6];
             $display("Time=%0t | counter=%d | din=%d", $time, counter, din);
      end 
      else if ( counter == 6'd29 ) begin 
            din = value_dst[7];
             $display("Time=%0t | counter=%d | din=%d", $time, counter, din);
      end 
      else begin 
            din = 8'd0;
      end 
end 


// -------------------------------------------
//                   COUNTER 
// -------------------------------------------

/* SEQUENTIAL LOGIC */
always@(posedge clk or negedge reset_n) begin

        if(reset_n == 1'b0) begin 
              counter <= 6'd0;
        end 

        else begin 
            counter <= ns_counter;
        end         
end

/* COMBINATIONAL LOGIC */
always@(*) begin 

        if(curr_state == STATE_EXECUTE) begin
                  if ( counter == 6'd29)  begin 
                        ns_counter = 6'd0;
                  end 
                  else begin 
                        ns_counter = counter + 6'd1;
                  end 
                 
        end 

        else begin 
              ns_counter = 6'd0;
        end 

end

endmodule 