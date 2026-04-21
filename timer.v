// D Flip Flop
module D_flip_flop(
    input RST,
    input D,
    input clk,
    output reg Q,
    output notQ
);

initial begin
    Q = 1'b0;
end

always @(posedge clk or posedge RST) begin
    if (RST)
        Q <= 1'b0;
    else
        Q <= D;
end

assign notQ = ~Q;

endmodule

module timer(
    input clk,
    input rst,
    input en,               
    input load,             
    input [5:0] load_value, 
    output [5:0] state      
);

    wire [5:0] Next_State;       
    wire [5:0] Current_State;     
    wire [5:0] Priority_State;    

    // Down counter logic using XOR bit-flip pattern
    assign Next_State[0] = ~Current_State[0];
    assign Next_State[1] = Current_State[1] ^ ~Current_State[0];
    assign Next_State[2] = Current_State[2] ^ (~Current_State[0] & ~Current_State[1]);
    assign Next_State[3] = Current_State[3] ^ (~Current_State[0] & ~Current_State[1] & ~Current_State[2]);
    assign Next_State[4] = Current_State[4] ^ (~Current_State[0] & ~Current_State[1] & ~Current_State[2] & ~Current_State[3]);
    assign Next_State[5] = Current_State[5] ^ (~Current_State[0] & ~Current_State[1] & ~Current_State[2] & ~Current_State[3] & ~Current_State[4]);

    // Priority: load > en > pause, stop at 0
    assign Priority_State = load ? load_value : en   ? (Current_State == 6'd0 ? 6'd0 : Next_State) : Current_State;

    D_flip_flop D0(.RST(rst), .D(Priority_State[0]), .clk(clk), .Q(Current_State[0]), .notQ());
    D_flip_flop D1(.RST(rst), .D(Priority_State[1]), .clk(clk), .Q(Current_State[1]), .notQ());
    D_flip_flop D2(.RST(rst), .D(Priority_State[2]), .clk(clk), .Q(Current_State[2]), .notQ());
    D_flip_flop D3(.RST(rst), .D(Priority_State[3]), .clk(clk), .Q(Current_State[3]), .notQ());
    D_flip_flop D4(.RST(rst), .D(Priority_State[4]), .clk(clk), .Q(Current_State[4]), .notQ());
    D_flip_flop D5(.RST(rst), .D(Priority_State[5]), .clk(clk), .Q(Current_State[5]), .notQ());

    assign state = Current_State;

endmodule