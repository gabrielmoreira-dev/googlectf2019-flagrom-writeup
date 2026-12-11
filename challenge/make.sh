#!/bin/bash

echo -e "\nÉ que eu quero evitar a fadiga.\n " 

echo -e  "\ncompilando com iverilog ... \n"
echo "$ iverilog -g2012 -Wall -s tb_seeprom \
-o sim_seeprom seeprom_icarus.sv tb_seeprom.sv"

#compilando de fato ! 
iverilog -g2012 -Wall -s tb_seeprom \
-o sim_seeprom seeprom_icarus.sv tb_seeprom.sv

echo -e "\n\nE lá vamos nós!\n\n"

echo -e "vvp  sim_seeprom\n" 
echo -e "gtkwave seeprom.vcd\n"

