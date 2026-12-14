# PiNetwork
A script that helps you install a network node and support Pioneers all over the world
# Pi Node Guided Auto-Setup (v3.1.0)

Welcome, Pioneer! Thank you for wanting to contribute to the network by running a Pi Node. This script helps you prepare a Windows PC for a stable 24/7 node setup in a clear, step-by-step way.

## 1. What Is in This Repository

This repository provides a clean, open-source setup script without bundled third-party binaries:
- Main setup script: `Pi_Node-Autosetup_V3.1.0.bat`
- Documentation: `README.md`
- License: `LICENSE`

> **Note:** Docker Desktop and Pi Node are not stored in this repository. Mode `[1]` uses `winget` (when available) to install Docker Desktop and opens the official Pi Node download page, or you can download both directly from the official links below.

### Important Before You Start
- If you download a ZIP archive from GitHub, extract all files to a normal folder first (for example, your Desktop or Downloads) before running the script.
- If you ever save or rename a script copy yourself, make sure it ends with `.bat` (for example: `Pi_Node-Autosetup_V3.1.0.bat`), **not** `.txt` or `.bat.txt`.
- To avoid hidden extensions in Windows File Explorer, select **View -> Show -> File name extensions**.

## 2. How to Proceed (Step by Step)

1. Open the folder containing `Pi_Node-Autosetup_V3.1.0.bat`.
2. Right-click `Pi_Node-Autosetup_V3.1.0.bat` and select **Run as administrator**.
3. Choose your mode in the menu:
   - **[1] Fresh New Node Setup:** Installs Docker Desktop via `winget` (or opens the official download page if `winget` is unavailable), opens the official Pi Node download page, and then configures and optimizes Windows, Firewall, Defender (optional), and WSL2.
   - **[2] Config & Optimize Only:** Skips software installation and directly configures and optimizes Windows, Firewall, Defender (optional), and WSL2 for an existing installation.
4. Review the glossary and summary, confirm with `Y`, and follow the final steps shown at the end (such as configuring a router DHCP reservation and port forwarding for TCP `31400-31409`, and rebooting if needed).

### Official Download Links
- **Docker Desktop:** https://www.docker.com/products/docker-desktop/
- **Pi Node:** https://minepi.com/pi-node/

## 3. Disclaimer (System Resources & Older Computers)

Running a node together with virtualization and container software (such as WSL2 and Docker) uses noticeable amounts of memory (RAM), processor power (CPU), and storage speed (disk I/O). On older computers or systems with limited RAM or free storage, running a node continuously can slow down everyday use. Monitor your system performance and only run what your PC can comfortably handle.

## 4. License

This project is released under the [MIT License](LICENSE). You are free to copy, modify, and distribute the script in accordance with the license terms.
