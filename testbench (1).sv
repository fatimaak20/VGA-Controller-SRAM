`timescale 1ns / 1ps

module tb_vga_sram_controller;

    logic        clk;
    logic        rst_n;
    logic        hsync;
    logic        vsync;
    logic [2:0]  vga_r;
    logic [2:0]  vga_g;
    logic [1:0]  vga_b;
    logic [18:0] sram_addr;
    logic [7:0]  sram_rdata;
    logic        sram_ce_n;
    logic        sram_oe_n;

    vga_sram_controller uut (
        .clk_25mhz  (clk),
        .rst_n      (rst_n),
        .hsync      (hsync),
        .vsync      (vsync),
        .vga_r      (vga_r),
        .vga_g      (vga_g),
        .vga_b      (vga_b),
        .sram_addr  (sram_addr),
        .sram_rdata (sram_rdata),
        .sram_ce_n  (sram_ce_n),
        .sram_oe_n  (sram_oe_n)
    );

    always begin
        #20 clk = ~clk;
    end
  
  assign sram_rdata = (!sram_ce_n && !sram_oe_n) ? sram_addr[7:0] : 8'hZZ;


    initial begin
     
        clk   = 0;
        rst_n = 1;
        
        #15;
        rst_n = 0; 
        #60;
        rst_n = 1;
        
        $display("[STUDENT-TB] System reset completed. Monitoring execution...");

        #40; 
        $display("[STUDENT-TB] Time=%0t | Pixel (0,0) Requested Address: %0d | Read Color Byte: %h", 
                 $time, sram_addr, sram_rdata);

        #25400;
        $display("[STUDENT-TB] Time=%0t | Near end of line 0. Address Requested: %0d | VGA Outputs Red=%b Green=%b Blue=%b", 
                 $time, sram_addr, vga_r, vga_g, vga_b);

        #800;
        $display("[STUDENT-TB] Time=%0t | Moved into Blanking Porch. Address: %0d | VGA Lines (Should be 0): R=%b G=%b B=%b", 
                 $time, sram_addr, vga_r, vga_g, vga_b);

        wait(hsync == 1'b0);
        $display("[STUDENT-TB] Time=%0t | HSYNC pulse caught pulling LOW successfully!", $time);
        
        wait(hsync == 1'b1);
        $display("[STUDENT-TB] Time=%0t | HSYNC pulse returned HIGH safely.", $time);

        #80000;
        
        $display("[STUDENT-TB] End of target window checks. Closing simulation.");
        $finish;
    end

    initial begin
        $dumpvars(0, tb_vga_sram_controller); 
    end

endmodule
