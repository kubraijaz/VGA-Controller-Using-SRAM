// MASTER
module vga_master #(
    parameter H_ACTIVE = 8,
    parameter H_FRONT  = 2,
    parameter H_SYNC   = 4,
    parameter H_BACK   = 2,
    parameter V_ACTIVE = 6,
    parameter V_FRONT  = 1,
    parameter V_SYNC   = 3,
    parameter V_BACK   = 2
)(
    input clk,
    input rst,

    output reg [9:0] addr,
    input [11:0] pixel,

    output hsync,
    output vsync,
    output [3:0] red,
    output [3:0] green,
    output [3:0] blue
);

localparam H_TOTAL = H_ACTIVE + H_FRONT + H_SYNC + H_BACK;
localparam V_TOTAL = V_ACTIVE + V_FRONT + V_SYNC + V_BACK;

reg [9:0] h_count;
reg [9:0] v_count;

wire video_on;

always @(posedge clk or posedge rst)
begin
    if(rst)
    begin
        h_count <= 0;
        v_count <= 0;
    end
    else
    begin
        if(h_count == H_TOTAL-1)
        begin
            h_count <= 0;

            if(v_count == V_TOTAL-1)
                v_count <= 0;
            else
                v_count <= v_count + 1;
        end
        else
            h_count <= h_count + 1;
    end
end

assign hsync = ~((h_count >= H_ACTIVE+H_FRONT) &&
                 (h_count < H_ACTIVE+H_FRONT+H_SYNC));

assign vsync = ~((v_count >= V_ACTIVE+V_FRONT) &&
                 (v_count < V_ACTIVE+V_FRONT+V_SYNC));

assign video_on = (h_count < H_ACTIVE) &&
                  (v_count < V_ACTIVE);

always @(*)
begin
    addr = h_count;
end

assign red   = video_on ? pixel[11:8] : 4'd0;
assign green = video_on ? pixel[7:4]  : 4'd0;
assign blue  = video_on ? pixel[3:0]  : 4'd0;

endmodule

// SLAVE
module vga_slave(

    input [9:0] addr,
    output [11:0] pixel

);

reg [11:0] mem [0:1023];

integer i;

initial
begin
    for(i=0;i<1024;i=i+1)
    begin
        if(i%3==0)
            mem[i]=12'hF00;
        else if(i%3==1)
            mem[i]=12'h0F0;
        else
            mem[i]=12'h00F;
    end
end

assign pixel = mem[addr];

endmodule

// TOP MODULE
module vga_top(

input clk,
input rst,

output hsync,
output vsync,

output [3:0] red,
output [3:0] green,
output [3:0] blue

);

wire [9:0] addr;
wire [11:0] pixel;

vga_master master(

.clk(clk),
.rst(rst),

.addr(addr),
.pixel(pixel),

.hsync(hsync),
.vsync(vsync),

.red(red),
.green(green),
.blue(blue)

);

vga_slave slave(

.addr(addr),
.pixel(pixel)

);

endmodule