# PI NODE GUIDED AUTO-SETUP (v3.2.2)

Welcome, Pioneer!

Thank you for wanting to contribute to the Pi Network by running a Pi Node.

This script helps you prepare your Windows PC for a stable, continuous Pi Node setup through a guided installation and configuration process.

## 1. WHAT IS INCLUDED IN THIS REPOSITORY

This repository contains:

- The main setup script: `Pi Node Setup_v3.2.2.bat`
- `README.md`
- `LICENSE` (MIT License)

No third-party binaries or installers are bundled in this repository. Docker Desktop is installed via the official Windows Package Manager (`winget`), and the official Pi Node download page is opened automatically (or you can download both manually from the links below).

**Important before starting:**

- If you rename or save a copy of the script, make sure the extension is `.bat`, not `.txt` or `.bat.txt`.
- To display file extensions in Windows Explorer, select **View → Show → File name extensions**.

## 2. HOW TO PROCEED

1. Right-click `Pi Node Setup_v3.2.2.bat`.
2. Select **Run as administrator**.
3. Choose your preferred setup mode:

**[1] Fresh New Node Setup**

Prepares WSL2, installs Docker Desktop via `winget`, opens the official Pi Node download page (or lets you download both manually), and configures Windows, Firewall, optional Microsoft Defender folder exclusions, and WSL2.

**[2] Configure & Optimize Only**

Skips software installation and configures Windows, Firewall, optional Microsoft Defender folder exclusions, and WSL2 for an existing Pi Node installation.

Before making system changes, the script provides an overview of the planned operations and asks for your confirmation. You can cancel before proceeding.

Review the information carefully before confirming.

A system restart may be required to complete certain configuration changes.

### Official download links

- Docker Desktop: https://www.docker.com/products/docker-desktop/
- Pi Node: https://minepi.com/pi-node/

## 3. WINDOWS SECURITY AND SYSTEM CONFIGURATION

Depending on your selected options and configuration, the script may:

- Disable AC sleep timeout (`0` minutes) so your PC stays awake while plugged in.
- Add an inbound Windows Firewall rule for TCP ports `31400–31409` on the **Private** network profile only.
- Optionally add Microsoft Defender folder exclusions for existing Docker data directories only (no WSL or Docker process exclusions are added; requires separate `[Y/N]` confirmation).
- Configure WSL2 resources in `.wslconfig` (allocates 50% of physical RAM capped at 12GB with proportional swap, sets `autoMemoryReclaim=gradual` under `[experimental]`, enables DNS tunneling/auto-proxy/page reporting, preserves unrelated settings, and creates a timestamped `.bak` backup of any existing `.wslconfig`).
- Check your active network adapter's firewall profile (`Private`, `Public`, or `DomainAuthenticated`) so you know whether inbound ports can reach your node.

These changes are intended to support a stable Pi Node environment.

Please review the proposed changes before confirming. Only proceed if you understand and accept the modifications.

## 4. NETWORK CONFIGURATION

For external connectivity, additional router configuration is necessary.

The script provides guidance and displays your active network adapter details for:

- DHCP reservation for your PC.
- Router port forwarding.
- TCP ports `31400–31409`.

Router configuration depends on your router model and internet provider.

Opening ports does not guarantee that your node will be externally reachable. Your network configuration and internet provider may impose additional restrictions (such as CGNAT).

## 5. SYSTEM REQUIREMENTS AND PERFORMANCE

Running WSL2, Docker Desktop and Pi Node continuously requires system resources.

Depending on your configuration, these components can use noticeable amounts of:

- RAM (memory).
- CPU processing power.
- SSD/storage capacity and disk I/O.

Older computers or systems with limited resources may experience reduced performance during everyday use.

Monitor your system resources and make sure your PC can comfortably handle continuous operation.

A stable internet connection and sufficient free disk space are also recommended.

## 6. IMPORTANT PRECAUTIONS

- Close important applications before starting system configuration.
- Keep backups of important personal files.
- Review the proposed configuration changes before accepting them.
- Use only trusted and authentic installation files.
- Download software only from official sources whenever possible.
- Do not interrupt an installation or configuration operation once it has started unless the script explicitly allows cancellation.

## 7. DISCLAIMER

This tool is provided as-is, without guarantees of uninterrupted operation or compatibility with every Windows configuration.

System performance and Pi Node connectivity depend on your hardware, Windows installation, network configuration and internet provider.

The script is an independent community utility and is not an official Pi Network product.

Use this software at your own discretion and always review the proposed system changes before proceeding.

**Enjoy running your Pi Node, Pioneer!**
