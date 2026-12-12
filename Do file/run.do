vlib work
vlog *v  +cover +define+SIM
vsim -voptargs=+acc FIFO_top -cover
add wave *
coverage save FIFO_top.ucdb -onexit
add wave -position insertpoint  \
sim:/FIFO_top/v_if/wr_en \
sim:/FIFO_top/v_if/rd_en \
sim:/FIFO_top/v_if/wr_ack \
sim:/FIFO_top/v_if/rst_n \
sim:/FIFO_top/v_if/data_in \
sim:/FIFO_top/v_if/data_out \
sim:/FIFO_top/v_if/full \
sim:/FIFO_top/v_if/empty \
sim:/FIFO_top/v_if/overflow \
sim:/FIFO_top/v_if/underflow \
sim:/FIFO_top/v_if/almostfull \
sim:/FIFO_top/v_if/almostempty \
sim:/FIFO_top/DUT/count \
sim:/shared_pkg::error_count \
sim:/shared_pkg::correct_count
run -all
coverage report -assertion -output assertion_report.txt
coverage report -cvg -details -output functional_coverage_report.txt
#quit -sim
#vcover report FIFO_top.ucdb -details -annotate -all -du=FIFO -output coverage_report.txt
