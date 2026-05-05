module ALU #(
   parameter CMD_WIDTH = 4, //minimum width should be 4
   parameter WIDTH = 8 //minimum width should be 4
)(
   input  wire clk,rst,mode,ce,cin,
   input  wire [1:0] inp_valid,
   input  wire [CMD_WIDTH-1:0] cmd,
   input  wire [WIDTH-1:0] op_a,op_b,
   output reg signed [2*WIDTH-1:0] res,
   output reg err,oflow,cout,g,l,e 
);
    reg start,done;
    reg [WIDTH-1:0] temp_a, temp_b;
    reg [CMD_WIDTH-1:0] prev_cmd;
    assign clk_new = clk & ce;
    always @(posedge clk_new or posedge rst) begin
        if (rst) begin
            res <= 0;
            err <= 0;
            oflow <= 0;
            cout <= 0;
            g <= 0;
            l <= 0;
            e <= 0;
            start <= 1;
            done <= 0;
            prev_cmd <= 14;
        end
        else begin
            res <= 0;
            err <= 0;
            oflow <= 0;
            cout <= 0;
            g <= 0;
            l <= 0;
            e <= 0;
            prev_cmd <= cmd;
            if(cmd != prev_cmd) begin
                start = 1; 
                done = 0; 
            end 
            if(mode) begin
               case(cmd)
                    0: begin
                        if(inp_valid==2'b11) begin
                            res <= op_a + op_b;
                            cout <= (op_a + op_b) > {WIDTH{1'b1}};
                        end
                    end
                    1: begin
                        if(inp_valid==2'b11) begin
                            res <= op_a - op_b;
                            oflow <= (op_a < op_b);
                        end
                    end
                    2: begin
                        if(inp_valid==2'b11) begin
                            res <= op_a + op_b + cin;
                            cout <= (op_a + op_b + cin) > {WIDTH{1'b1}};
                        end
                    end
                    3: begin
                        if(inp_valid==2'b11) begin
                            res <= op_a - op_b - cin;
                            oflow <= (op_a < (op_b + cin));
                        end
                    end
                    4: begin
                        if(inp_valid[0]) begin
                            res <= op_a + 1'b1;
                            cout <= (op_a + 1'b1) > {WIDTH{1'b1}};
                        end
                    end
                    5: begin
                        if(inp_valid[0]) begin
                            res <= op_a - 1'b1;
                            oflow <= (op_a == 0);
                        end
                    end
                    6: begin
                        if(inp_valid[1]) begin
                            res <= op_b + 1'b1;
                            cout <= (op_b + 1'b1) > {WIDTH{1'b1}};
                        end
                    end
                    7: begin
                        if(inp_valid[1]) begin
                            res <= op_b - 1'b1;
                            oflow <= (op_b == 0);
                        end
                    end
                    8: begin
                        if(inp_valid==2'b11) begin
                            if (op_a>op_b) g<=1;
                            else if (op_a<op_b) l<=1;
                            else e<=1;
                        end
                    end
                    9: begin
                        if(start) begin
                            temp_a <= op_a + 1'b1;
                            temp_b <= op_b + 1'b1;
                            start <= 0;
                            done <= 1;
                        end
                        if(done) begin
                            res <= temp_a * temp_b;
                            done <= 0;
                            start <= 1;
                        end
                    end
                    10: begin
                        if(start) begin
                            temp_a <= op_a << 1;
                            start <= 0;
                            done <= 1;
                        end
                        if(done) begin
                            res <= temp_a * op_b;
                            done <= 0;
                            start <= 1;
                        end
                    end
                    11: begin
                        if (inp_valid==2'b11) begin
                            res <= $signed(op_a) + $signed(op_b);
                            {g,l,e} <= ($signed(op_a) == $signed(op_b)) ? 3'b001 : ($signed(op_a) > $signed(op_b)) ? 3'b100 : 3'b010; 
                        end
                    end
                    12: begin
                        if (inp_valid==2'b11) begin
                            res <= $signed(op_a) - $signed(op_b);
                            {g,l,e} <= ($signed(op_a) == $signed(op_b)) ? 3'b001 : ($signed(op_a) > $signed(op_b)) ? 3'b100 : 3'b010; 
                        end
                    end
               endcase 
            end
            else begin
                case (cmd)
                    0: begin
                        if(inp_valid==2'b11) res <= op_a & op_b;
                    end
                    1: begin
                        if(inp_valid==2'b11) res <= ~(op_a & op_b);
                    end
                    2: begin
                        if(inp_valid==2'b11) res <= op_a | op_b;
                    end
                    3: begin
                        if(inp_valid==2'b11) res <= ~(op_a | op_b);
                    end
                    4: begin
                        if(inp_valid==2'b11) res <= op_a ^ op_b;
                    end
                    5: begin
                        if(inp_valid==2'b11) res <= ~(op_a ^ op_b);
                    end
                    6: begin
                        if(inp_valid[0]) res <= ~op_a;
                    end
                    7: begin
                        if(inp_valid[1]) res <= ~op_b;
                    end
                    8: begin
                        if(inp_valid[0]) res[WIDTH-1:0] <= op_a >> 1;
                    end
                    9: begin
                        if(inp_valid[0]) res[WIDTH-1:0] <= op_a << 1;
                    end
                    10: begin
                        if(inp_valid[1]) res[WIDTH-1:0] <= op_b >> 1;
                    end
                    11: begin
                        if(inp_valid[1]) res[WIDTH-1:0] <= op_b << 1;
                    end
                    12: begin
                        if(inp_valid==2'b11) begin
                            if(|op_b[WIDTH-1:4]==1'b1) err <= 1; 
                            case (op_b[2:0])
                                0: res[WIDTH-1:0] <= op_a; 
                                1: res[WIDTH-1:0] <= {op_a[WIDTH-2:0], op_a[WIDTH-1]}; 
                                2: res[WIDTH-1:0] <= {op_a[WIDTH-3:0], op_a[WIDTH-1:WIDTH-2]}; 
                                3: res[WIDTH-1:0] <= {op_a[WIDTH-4:0], op_a[WIDTH-1:WIDTH-3]}; 
                                4: res[WIDTH-1:0] <= {op_a[WIDTH-5:0], op_a[WIDTH-1:WIDTH-4]}; 
                                5: res[WIDTH-1:0] <= {op_a[WIDTH-6:0], op_a[WIDTH-1:WIDTH-5]}; 
                                6: res[WIDTH-1:0] <= {op_a[WIDTH-7:0], op_a[WIDTH-1:WIDTH-6]}; 
                                7: res[WIDTH-1:0] <= {op_a[WIDTH-8:0], op_a[WIDTH-1:WIDTH-7]}; 
                                default: res[WIDTH-1:0] <= op_a; 
                            endcase
                        end
                    end
                    13: begin
                        if(inp_valid==2'b11) begin
                            if(|op_b[WIDTH-1:4]==1'b1) err <= 1; 
                            case (op_b[2:0])
                                0: res[WIDTH-1:0] <= op_a; 
                                1: res[WIDTH-1:0] <= {op_a[0], op_a[WIDTH-1:1]};
                                2: res[WIDTH-1:0] <= {op_a[1:0], op_a[WIDTH-1:2]}; 
                                3: res[WIDTH-1:0] <= {op_a[2:0], op_a[WIDTH-1:3]};
                                4: res[WIDTH-1:0] <= {op_a[3:0], op_a[WIDTH-1:4]}; 
                                5: res[WIDTH-1:0] <= {op_a[4:0], op_a[WIDTH-1:5]}; 
                                6: res[WIDTH-1:0] <= {op_a[5:0], op_a[WIDTH-1:6]}; 
                                7: res[WIDTH-1:0] <= {op_a[6:0], op_a[WIDTH-1:7]}; 
                                default: res[WIDTH-1:0] <= op_a; 
                            endcase
                        end
                    end
                endcase
            end
        end
    end

    always @( *) begin
        if(mode && (cmd == 11||cmd == 12)) begin
            oflow <= (op_a[WIDTH-1] == op_b[WIDTH-1]) && (res[WIDTH-1] != op_a[WIDTH-1]); 
        end
        else
            oflow <= 0;
    end
    
endmodule //ALU
