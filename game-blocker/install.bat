@echo off
:: Double-click to install. Asks for Administrator rights.
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \"%~dp0Install-GameBlock.ps1\"; pause'"
