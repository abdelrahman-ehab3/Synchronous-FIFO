import FIFO_transaction_pkg::*;
import FIFO_coverage_pkg::*;
import FIFO_scoreboard_pkg::*;
import shared_pkg::*;

module FIFO_mon(FIFO_if.mon v_if);

FIFO_transaction m_txn = new();
FIFO_coverage m_cov = new();
FIFO_scoreboard m_sb = new();

initial begin
    forever begin
        @(drv_done);
        m_txn.rst_n = v_if.rst_n;
        m_txn.data_in = v_if.data_in;
        m_txn.wr_en = v_if.wr_en;
        m_txn.rd_en = v_if.rd_en;
        m_txn.data_out = v_if.data_out;
        m_txn.wr_ack = v_if.wr_ack;
        m_txn.overflow = v_if.overflow;
        m_txn.underflow = v_if.underflow;
        m_txn.full = v_if.full;
        m_txn.empty = v_if.empty;
        m_txn.almostfull = v_if.almostfull;
        m_txn.almostempty = v_if.almostempty;
        fork
            m_cov.sample_data(m_txn);
            m_sb.check_data(m_txn);
        join
        if(test_finished)begin
            $display("TEST FINISHED");
            $display("Correcet counter = %0d, Error counter = %0d",correct_count,error_count);
            $stop;
        end
    end
end
endmodule