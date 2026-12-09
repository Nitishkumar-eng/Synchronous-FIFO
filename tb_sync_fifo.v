`timescale 1ns/1ps
module tb_sync_fifo #(parameter DATA_WIDTH=8, DEPTH=8);
    reg clk=0, rst=1, wr_en=0, rd_en=0;
    reg [DATA_WIDTH-1:0] data_in=0, expected=0;
    wire [DATA_WIDTH-1:0] data_out;
    wire full, empty;
    sync_fifo #(DATA_WIDTH,DEPTH) dut(.*);
    always #5 clk=~clk;

    // Shift-register model keeps the oldest entry at index zero.
    reg [DATA_WIDTH-1:0] model[0:DEPTH-1];
    integer used=0, step=0, k;
    task automatic cycle(input reset, push, pop);
        integer i;
        reg accept;
        begin
            @(negedge clk);
            rst=reset; wr_en=push; rd_en=pop; data_in=step;
            step=step+1;
            accept=push && used<DEPTH;
            if (reset) begin
                used=0;
                expected=0;
            end else begin
                if (pop && used>0) begin
                    expected=model[0];
                    used=used-1;
                    for (i=0;i<used;i=i+1) model[i]=model[i+1];
                end
                if (accept) begin
                    model[used]=data_in;
                    used=used+1;
                end
            end
            @(posedge clk); #1;
            if (data_out!==expected || full!==(used==DEPTH) || empty!==(used==0))
                $fatal(1,"step %0d occupancy %0d expected %h got %h full=%b empty=%b",
                       step,used,expected,data_out,full,empty);
        end
    endtask
    initial begin
        if ($test$plusargs("dump")) begin
            $dumpfile("fifo.vcd");
            $dumpvars(0,tb_sync_fifo);
        end
        cycle(1,1,1);
        cycle(0,0,1);
        cycle(0,1,1);
        repeat(DEPTH) cycle(0,1,0);
        cycle(0,1,1);
        repeat(3*DEPTH) cycle(0,1,1);
        cycle(1,0,0);
        for(k=0;k<2000;k=k+1) cycle(0,$urandom_range(1,0),$urandom_range(1,0));
        repeat(DEPTH+1) cycle(0,0,1);
        $display("PASS depth=%0d cycles=%0d",DEPTH,step);
        $finish;
    end
endmodule
