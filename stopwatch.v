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

// Full Adder
module full_adder(
    input A,
    input B,
    input Cin,
    output Y,
    output Cout
);

assign Y    = A ^ B ^ Cin;
assign Cout = (A & B) | (A & Cin) | (B & Cin);

endmodule

module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     
);

    wire [5:0] Next_State;      
    wire [5:0] Current_State;   
    wire [5:0] Logic_Next;      
    wire [4:0] Carry_Wires;     
    wire Mod_Hit;               

    // 6-bit ripple carry adder (Current_State + 1)
    full_adder FA0(.A(Current_State[0]), .B(1'b1), .Cin(1'b0),        .Y(Next_State[0]), .Cout(Carry_Wires[0]));
    full_adder FA1(.A(Current_State[1]), .B(1'b0), .Cin(Carry_Wires[0]), .Y(Next_State[1]), .Cout(Carry_Wires[1]));
    full_adder FA2(.A(Current_State[2]), .B(1'b0), .Cin(Carry_Wires[1]), .Y(Next_State[2]), .Cout(Carry_Wires[2]));
    full_adder FA3(.A(Current_State[3]), .B(1'b0), .Cin(Carry_Wires[2]), .Y(Next_State[3]), .Cout(Carry_Wires[3]));
    full_adder FA4(.A(Current_State[4]), .B(1'b0), .Cin(Carry_Wires[3]), .Y(Next_State[4]), .Cout(Carry_Wires[4]));
    full_adder FA5(.A(Current_State[5]), .B(1'b0), .Cin(Carry_Wires[4]), .Y(Next_State[5]), .Cout());

    // Detect 59 (6'b111011)
    assign Mod_Hit = Current_State[5] & Current_State[4] & Current_State[3] 
                   & ~Current_State[2] & Current_State[1] & Current_State[0];

    assign Logic_Next = en ? (Mod_Hit ? 6'd0 : Next_State) : Current_State;

    // 6 state flip-flops
    D_flip_flop D0(.RST(rst), .D(Logic_Next[0]), .clk(clk), .Q(Current_State[0]), .notQ());
    D_flip_flop D1(.RST(rst), .D(Logic_Next[1]), .clk(clk), .Q(Current_State[1]), .notQ());
    D_flip_flop D2(.RST(rst), .D(Logic_Next[2]), .clk(clk), .Q(Current_State[2]), .notQ());
    D_flip_flop D3(.RST(rst), .D(Logic_Next[3]), .clk(clk), .Q(Current_State[3]), .notQ());
    D_flip_flop D4(.RST(rst), .D(Logic_Next[4]), .clk(clk), .Q(Current_State[4]), .notQ());
    D_flip_flop D5(.RST(rst), .D(Logic_Next[5]), .clk(clk), .Q(Current_State[5]), .notQ());

    assign state = Current_State;

endmodule