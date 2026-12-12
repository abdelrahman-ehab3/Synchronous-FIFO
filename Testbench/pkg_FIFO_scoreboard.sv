package FIFO_scoreboard_pkg;
import shared_pkg::*;
import FIFO_transaction_pkg::*;
    class FIFO_scoreboard;
        parameter FIFO_WIDTH = 16;
        parameter FIFO_DEPTH = 8;
        localparam max_fifo_addr = $clog2(FIFO_DEPTH);

        logic [FIFO_WIDTH-1:0] data_out_ref;
        logic wr_ack_ref, overflow_ref;
        logic full_ref, empty_ref, almostfull_ref, almostempty_ref, underflow_ref;

        logic [FIFO_WIDTH-1:0] mem_ref [FIFO_DEPTH-1:0];
        logic [max_fifo_addr-1:0] wr_ptr_ref, rd_ptr_ref;
        logic [max_fifo_addr:0] count_ref;

        function new();
            wr_ptr_ref = 0;
            rd_ptr_ref = 0;
            count_ref  = 0;
        endfunction

        function void reference_model(FIFO_transaction F_txn);
            if (!F_txn.rst_n) begin
                wr_ptr_ref = 0;
                rd_ptr_ref = 0;
                count_ref  = 0;
            end
            else begin
                full_ref  = (count_ref == FIFO_DEPTH);
                empty_ref = (count_ref == 0);

                wr_ack_ref    = 0;
                overflow_ref  = 0;
                underflow_ref = 0;

                // write
                if (F_txn.wr_en && !full_ref) begin
                    mem_ref[wr_ptr_ref] = F_txn.data_in;
                    wr_ptr_ref = wr_ptr_ref + 1;
                    wr_ack_ref = 1;
                end

                else if (F_txn.wr_en && full_ref)
                    overflow_ref = 1;

                // read
                if (F_txn.rd_en && !empty_ref) begin
                    data_out_ref = mem_ref[rd_ptr_ref];
                    rd_ptr_ref = rd_ptr_ref + 1;
                end

                else if (F_txn.rd_en && empty_ref)
                    underflow_ref = 1;

                // count
                case ({F_txn.wr_en && !full_ref, F_txn.rd_en && !empty_ref})
                    2'b10:   count_ref = count_ref + 1;
                    2'b01:   count_ref = count_ref - 1;
                    default: count_ref = count_ref;
                endcase

                full_ref        = (count_ref == FIFO_DEPTH);
                empty_ref       = (count_ref == 0);
                almostfull_ref  = (count_ref == FIFO_DEPTH-1);
                almostempty_ref = (count_ref == 1);
            end
        endfunction

        function void check_data(FIFO_transaction F_txn);
            reference_model(F_txn);
            if (F_txn.data_out !== data_out_ref) begin
                $display("Error");
                error_count++;
            end
            else begin
                correct_count++;
            end
        endfunction
    endclass
endpackage