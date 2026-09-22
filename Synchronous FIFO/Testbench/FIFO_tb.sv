import FIFO_transaction_pkg::*;
import FIFO_coverage_pkg::*;
import FIFO_scoreboard_pkg::*;
import shared_pkg::*;

module FIFO_tb(FIFO_if.tb v_if);

FIFO_transaction txn = new();

task assert_reset();
    v_if.rst_n = 0;
    v_if.wr_en = 0;
    v_if.rd_en = 0;
    v_if.data_in = 0;
    @(negedge v_if.clk);
    v_if.rst_n = 1;
    @(negedge v_if.clk);
endtask

initial begin
    assert_reset();
    repeat(1000)begin
        assert(txn.randomize());
        v_if.rst_n = txn.rst_n;
        v_if.data_in = txn.data_in;
        v_if.wr_en = txn.wr_en;
        v_if.rd_en = txn.rd_en;
        @(negedge v_if.clk);
        -> drv_done;
        #0;
    end
    test_finished = 1;
    -> drv_done;
end

endmodule