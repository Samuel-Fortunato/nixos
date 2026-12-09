# ESP32 debugging environment

This branch retains the Neovim DAP integration and USB JTAG permission rule.
The flake files here are a snapshot of the separate SEA development environment (ESP-IDF 6.1). They are not imported by NixOS.

To restore debugging later, restore the DAP integration and udev rule from this branch. Compare the saved flake with the current SEA flake and restore the cdtAdapter package and its nativeBuildInputs entry without overwriting newer SDK settings. Reload direnv and activate the system and Home Manager configurations.
