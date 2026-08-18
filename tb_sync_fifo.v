`timescale 1ns/1ps

module tb_sync_fifo;

    parameter DATA_WIDTH = 8;
    parameter DEPTH      = 8;

    // Testbench signals
    reg                   clk;
    reg                   rst;
    reg                   wr_en;
    reg                   rd_en;
    reg  [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire                  full;
    wire                  empty;

    // Instantiate FIFO
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk      (clk),
        .rst      (rst),
        .wr_en    (wr_en),
        .rd_en    (rd_en),
        .data_in  (data_in),
        .data_out (data_out),
        .full     (full),
        .empty    (empty)
    );

    // Clock generation
    initial begin
        clk = 0;

        forever #5 clk = ~clk;
    end

    // Waveform generation
    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, tb_sync_fifo);
    end

    // Test sequence
    initial begin

        // Initial values
        rst    = 1;
        wr_en  = 0;
        rd_en  = 0;
        data_in = 0;

        // Reset
        #12;

        rst = 0;

        $display("--------------------------------------");
        $display("       SYNCHRONOUS FIFO TEST");
        $display("--------------------------------------");

        // -----------------------------
        // WRITE TEST
        // -----------------------------

        write_data(8'h11);
        write_data(8'h22);
        write_data(8'h33);
        write_data(8'h44);

        // -----------------------------
        // READ TEST
        // -----------------------------

        read_data(8'h11);
        read_data(8'h22);
        read_data(8'h33);
        read_data(8'h44);

        // -----------------------------
        // FILL FIFO
        // -----------------------------

        $display("\nFilling FIFO...");

        write_data(8'hA1);
        write_data(8'hA2);
        write_data(8'hA3);
        write_data(8'hA4);
        write_data(8'hA5);
        write_data(8'hA6);
        write_data(8'hA7);
        write_data(8'hA8);

        #2;

        if (full)
            $display("PASS: FIFO FULL detected");
        else
            $display("FAIL: FIFO FULL not detected");

        // -----------------------------
        // EMPTY FIFO
        // -----------------------------

        read_data(8'hA1);
        read_data(8'hA2);
        read_data(8'hA3);
        read_data(8'hA4);
        read_data(8'hA5);
        read_data(8'hA6);
        read_data(8'hA7);
        read_data(8'hA8);

        #2;

        if (empty)
            $display("PASS: FIFO EMPTY detected");
        else
            $display("FAIL: FIFO EMPTY not detected");

        // -----------------------------
        // FINISH
        // -----------------------------

        $display("\n--------------------------------------");
        $display("       FIFO TEST COMPLETED");
        $display("--------------------------------------");

        #20;

        $finish;

    end


    // -----------------------------------
    // WRITE TASK
    // -----------------------------------

    task write_data(input [DATA_WIDTH-1:0] data);

        begin

            @(posedge clk);

            if (!full) begin

                wr_en   = 1;
                data_in = data;

                @(posedge clk);

                wr_en = 0;

                $display("WRITE : %h", data);

            end

            else begin

                $display("WRITE BLOCKED - FIFO FULL");
            end

        end

    endtask


    // -----------------------------------
    // READ TASK
    // -----------------------------------

    task read_data(input [DATA_WIDTH-1:0] expected);

        begin

            @(posedge clk);

            if (!empty) begin

                rd_en = 1;

                @(posedge clk);

                rd_en = 0;

                #1;

                if (data_out == expected)

                    $display("READ  : %h  --> PASS", data_out);

                else

                    $display(
                        "READ  : %h  --> FAIL (Expected %h)",
                        data_out,
                        expected
                    );

            end

            else begin

                $display("READ BLOCKED - FIFO EMPTY");
            end

        end

    endtask

endmodule