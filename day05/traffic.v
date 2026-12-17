`timescale 1ns/1ps

module traffic #(parameter RED_CYCLES=5,parameter GREEN_CYCLES=5,parameter YELLOW_CYCLES=2)(input wire clk,input wire reset,output reg red,output reg yellow,output reg green);

localparam MAX_RG = (RED_CYCLES>GREEN_CYCLES)?RED_CYCLES:GREEN_CYCLES;
localparam MAX_CYCLES = (MAX_RG>YELLOW_CYCLES)?MAX_RG:YELLOW_CYCLES;
localparam CNT_WIDTH = (MAX_CYCLES>1)? $clog2(MAX_CYCLES):1;

localparam [1:0] S_RED=2'd0,S_GREEN=2'd1,S_YELLOW=2'd2;

reg [1:0] state,next_state;
reg[CNT_WIDTH-1:0] count;

always @(posedge clk) begin
    if(reset)
    state<=S_RED;
    else
    state<=next_state;
end

always @(posedge clk) begin
    if(reset || (next_state!=state))
    count<={CNT_WIDTH{1'b0}};
    else
    count<=count+1'b1;
end

always @(*) begin
    next_state=state;
    case(state)
    S_RED: begin
        if(count==RED_CYCLES -1)
        next_state=S_GREEN;
    end
    S_GREEN: begin
        if(count==GREEN_CYCLES-1)
        next_state=S_YELLOW;
    end
    S_YELLOW: begin
        if(count==YELLOW_CYCLES-1)
        next_state=S_RED;
    end
    default: begin
        next_state=S_RED;
    end
    endcase
end

always @(*) begin
    red=1'b0;
    yellow=1'b0;
    green=1'b0;
    case(state)
    S_RED: red=1'b1;
    S_GREEN: green=1'b1;
    S_YELLOW: yellow=1'b1;
    default: red=1'b1;
    endcase
end
endmodule