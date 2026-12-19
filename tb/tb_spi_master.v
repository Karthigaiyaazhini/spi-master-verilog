`timescale 1ns/1ps

module tb_spi_master;
    localparam CLK_DIV = 4;

    reg        clk;
    reg        rst_n;
    reg        start;
    reg  [7:0] tx_data;
    wire [7:0] rx_data;
    wire       busy;
    wire       done;
    wire       sclk;
    wire       mosi;
    wire       cs_n;

    integer    errors = 0;

    // Loopback MOSI -> MISO
    spi_master #(
        .CLK_DIV (CLK_DIV)
    ) dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .start   (start),
        .tx_data (tx_data),
        .rx_data (rx_data),
        .busy    (busy),
        .done    (done),
        .sclk    (sclk),
        .mosi    (mosi),
        .miso    (mosi),
        .cs_n    (cs_n)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task send_and_check(input [7:0] data);
        begin
            @(negedge clk);
            tx_data = data;
            start   = 1'b1;
            @(negedge clk);
            start   = 1'b0;

            wait (done == 1'b1);
            #1;
            if (rx_data !== data) begin
                $display("FAIL: Sent 8'h%02h, received 8'h%02h", data, rx_data);
                errors = errors + 1;
            end else begin
                $display("PASS: SPI loopback 8'h%02h", rx_data);
            end
            @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("spi_master.vcd");
        $dumpvars(0, tb_spi_master);

        rst_n = 0; start = 0; tx_data = 8'h00;
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        send_and_check(8'hA5);
        send_and_check(8'h3C);
        send_and_check(8'hFF);
        send_and_check(8'h00);
        send_and_check(8'h5A);

        if (errors == 0)
            $display("\n=== ALL SPI MASTER LOOPBACK TESTS PASSED (0 errors) ===");
        else
            $display("\n=== SPI MASTER TESTS FAILED (%0d errors) ===", errors);
        $finish;
    end
endmodule
