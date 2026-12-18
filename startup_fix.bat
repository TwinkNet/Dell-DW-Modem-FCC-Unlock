@echo off

reg import "C:\Program Files (x86)\DW5932e Snapdragon X62 5G\Utilities\SIM based Firmware Switching Tool\SystemSKU.reg"

net stop "DW5932e_SIMSVC" /y

net start "DW5932e_SIMSVC"