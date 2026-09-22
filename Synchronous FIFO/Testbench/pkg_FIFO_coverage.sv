package FIFO_coverage_pkg;
import FIFO_transaction_pkg::*;

    class FIFO_coverage;

        FIFO_transaction F_cvg_txn = new();
        
        covergroup g1;
            write_enable : coverpoint F_cvg_txn.wr_en {
                bins wr_en_bins[] = {[0:1]};
            }
            read_enable : coverpoint F_cvg_txn.rd_en {
                bins rd_en_bins[] = {[0:1]};
            }
            wr_ack : coverpoint F_cvg_txn.wr_ack {
                bins wr_ack_bins[] = {[0:1]};
            }
            overflow : coverpoint F_cvg_txn.overflow {
                bins overflow_bins[] = {[0:1]};
            }
            full : coverpoint F_cvg_txn.full {
                bins full_bins[] = {[0:1]};
            }
            empty : coverpoint F_cvg_txn.empty {
                bins empty_bins[] = {[0:1]};
            }
            almostfull : coverpoint F_cvg_txn.almostfull {
                bins almostfull_bins[] = {[0:1]};
            }
            almostempty : coverpoint F_cvg_txn.almostempty {
                bins almostempty_bins[] = {[0:1]};
            }
            underflow : coverpoint F_cvg_txn.underflow {
                bins underflow_bins[] = {[0:1]};
            }
            cc : cross write_enable , read_enable , wr_ack , overflow , full , empty , almostfull , almostempty , underflow {
                bins wr_ack_cc = binsof(write_enable.wr_en_bins) && binsof(read_enable.rd_en_bins) && binsof(wr_ack.wr_ack_bins);
                bins overflow_cc = binsof(write_enable.wr_en_bins) && binsof(read_enable.rd_en_bins) && binsof(overflow.overflow_bins);
                bins full_cc = binsof(write_enable.wr_en_bins) && binsof(read_enable.rd_en_bins) && binsof(full.full_bins);
                bins empty_cc = binsof(write_enable.wr_en_bins) && binsof(read_enable.rd_en_bins) && binsof(empty.empty_bins);
                bins almostfull_cc = binsof(write_enable.wr_en_bins) && binsof(read_enable.rd_en_bins) && binsof(almostfull.almostfull_bins);
                bins almostempty_cc = binsof(write_enable.wr_en_bins) && binsof(read_enable.rd_en_bins) && binsof(almostempty.almostempty_bins);
                bins underflow_cc = binsof(write_enable.wr_en_bins) && binsof(read_enable.rd_en_bins) && binsof(underflow.underflow_bins);
                option.weight = 5;
                option.cross_auto_bin_max = 0;
            }
        endgroup
        
        function new ();
            g1 = new();
        endfunction

        function void sample_data(FIFO_transaction F_txn);
            F_cvg_txn = F_txn;
            g1.sample();
        endfunction
    endclass
endpackage