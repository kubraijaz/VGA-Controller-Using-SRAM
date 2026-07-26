`timescale 1ns/1ps

module tb_vga;

reg clk;
reg rst;

wire hsync;
wire vsync;

wire [3:0] red;
wire [3:0] green;
wire [3:0] blue;

vga_top dut(

.clk(clk),
.rst(rst),

.hsync(hsync),
.vsync(vsync),

.red(red),
.green(green),
.blue(blue)

);

always #20 clk = ~clk;

initial
begin

$dumpfile("dump.vcd");
$dumpvars(0,tb_vga);

clk=0;
rst=1;

$display(" VGA Controller Simulation");

#80;

rst=0;

$display("[%0t] Reset Released",$time);

#1000;

$display("[%0t] Simulation Finished",$time);

$finish;

end

initial
begin

$monitor("Time=%0t H=%d V=%d Addr=%d Pixel=%h HS=%b VS=%b R=%h G=%h B=%h",

$time,

dut.master.h_count,
dut.master.v_count,

dut.addr,

dut.pixel,

hsync,
vsync,

red,
green,
blue);

end

endmodule