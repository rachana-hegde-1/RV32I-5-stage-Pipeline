@echo off
cd /d "%~dp0program"
if not exist ..\sim mkdir ..\sim
iverilog -g2001 -o ..\sim\program_counter.vvp ..\rtl\program_counter.v ..\tb\tb_program_counter.v
vvp ..\sim\program_counter.vvp > ..\sim\tb_program_counter.log
iverilog -g2001 -o ..\sim\instruction_memory.vvp ..\rtl\instruction_memory.v ..\tb\tb_instruction_memory.v
vvp ..\sim\instruction_memory.vvp > ..\sim\tb_instruction_memory.log
iverilog -g2001 -o ..\sim\if_id_register.vvp ..\rtl\if_id_register.v ..\tb\tb_if_id_register.v
vvp ..\sim\if_id_register.vvp > ..\sim\tb_if_id_register.log
iverilog -g2001 -o ..\sim\fetch_stage.vvp ..\rtl\program_counter.v ..\rtl\pc_adder.v ..\rtl\instruction_memory.v ..\rtl\if_id_register.v ..\tb\tb_fetch_stage.v
vvp ..\sim\fetch_stage.vvp > ..\sim\tb_fetch_stage.log
findstr /c:"PASS" /c:"FAIL" ..\sim\*.log
cd ..
