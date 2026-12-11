@echo off
cd /d "%~dp0\..\.."

iverilog -g2005 -o sim\m2\decoder_sim rtl\instruction_decoder.v tb\m2\tb_instruction_decoder.v
vvp sim\m2\decoder_sim > sim\m2\instruction_decoder.log

iverilog -g2005 -o sim\m2\register_file_sim rtl\register_file.v tb\m2\tb_register_file.v
vvp sim\m2\register_file_sim > sim\m2\register_file.log

iverilog -g2005 -o sim\m2\immediate_generator_sim rtl\immediate_generator.v tb\m2\tb_immediate_generator.v
vvp sim\m2\immediate_generator_sim > sim\m2\immediate_generator.log

iverilog -g2005 -o sim\m2\control_unit_sim rtl\control_unit.v tb\m2\tb_control_unit.v
vvp sim\m2\control_unit_sim > sim\m2\control_unit.log

iverilog -g2005 -o sim\m2\decode_stage_sim rtl\instruction_decoder.v rtl\register_file.v rtl\immediate_generator.v rtl\control_unit.v rtl\decode_stage.v tb\m2\tb_decode_stage.v
vvp sim\m2\decode_stage_sim > sim\m2\decode_integration.log
