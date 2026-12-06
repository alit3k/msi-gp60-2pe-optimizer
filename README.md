# MSI GP60 2PE Leopard Optimizer (2026 Edition)

A clean, reversible set of PowerShell scripts and tuning guides built specifically to keep the **MSI GP60 2PE Leopard (`MS-16GH`)** fast, cool, and responsive on modern Windows 10/11 (including Windows 11 LTSC).

Every script is transparent, uses native Windows tools, avoids third-party "PC booster" bloat, and can be undone cleanly with `revert_all_tweaks.ps1`.

---

## Target Hardware

| Component | MSI GP60 2PE Leopard (`MS-16GH`) Spec |
| :--- | :--- |
| **CPU** | 4th-Gen Intel Haswell `i5-4200H` (2C/4T) or `i7-4700HQ` (4C/8T) |
| **iGPU** | Intel HD Graphics 4600 (final official driver `20.19.15.5171`) |
| **dGPU** | NVIDIA GeForce 840M 2 GB DDR3 (Maxwell `GM108`, final **R580/582** legacy branch) |
| **RAM** | DDR3L-1600 SODIMM (2 slots, up to 16 GB dual-channel) |
| **Storage** | 2.5" SATA bay + mSATA slot + optical bay (2.5" caddy compatible) |
| **LAN** | Killer E2200 Gigabit Ethernet |
| **Final Official BIOS** | `E16GHIMS.10I` (May 2016) |

---

## Repository Contents

| File | Admin Needed? | What It Does |
| :--- | :---: | :--- |
| `scan_system.ps1` | No | Read-only audit of BIOS, CPU, RAM, GPUs, SSD TRIM, power plan, services, visuals, and NIC link speed. |
| `run_user_tweaks.cmd` / `apply_user_tweaks.ps1` | No | Disables Windows Transparency and heavy animations (keeps ClearType fonts & thumbnails), enables Game Mode, disables GameDVR, and routes browsers to Intel HD 4600 so the 840M stays cool in `P8`. |
| `run_as_admin.cmd` / `apply_admin_tweaks.ps1` | Yes | Activates a tuned **High Performance** AC plan (5% min CPU, 100% max, core parking off, PCIe ASPM off), disables `DiagTrack` and `SysMain`, sets `Spooler` to Manual, enables Memory Compression, and prompts `[y/N]` for `WSearch` and Haswell Spectre/Meltdown override. |
| `run_finalize_as_admin.cmd` / `finalize_cleanup.ps1` | Yes | Optional cleanup: trims `NVIDIA App` / `FrameView SDK` (keeping driver + PhysX), removes duplicate power plans, and registers a Windows logon Task Scheduler entry for **ThrottleStop**. |
| `revert_all_tweaks.ps1` | Optional | Restores user-level settings (and system services, Balanced power plan, mitigations, and scheduled task when run as Administrator). |
| `GP60_2PE_TOOL_GUIDE.md` | Guide | Step-by-step setup for **DDU + NVIDIA R580/582**, **ThrottleStop** Haswell undervolting, and **MSI Afterburner** 840M tuning. |

---

## Quick Start

1. **Audit your current setup (read-only):**
   Right-click `scan_system.ps1` -> **Run with PowerShell** (or run `powershell -ExecutionPolicy Bypass -File .\scan_system.ps1`).
2. **Apply user-level Windows & Optimus GPU tweaks:**
   Double-click `run_user_tweaks.cmd`.
3. **Apply system-level power plan & service tweaks:**
   Double-click `run_as_admin.cmd` and follow the optional `[y/N]` prompts.
4. **Follow [GP60_2PE_TOOL_GUIDE.md](GP60_2PE_TOOL_GUIDE.md)** to:
   - Clean-install the final **NVIDIA R580/582** GeForce 840M driver using **DDU** in Safe Mode.
   - Undervolt your Haswell CPU in **ThrottleStop** (`-50 mV` starting point -> typically `-60 mV` to `-80 mV` stable; drops load temps by 8 to 15 C).
   - Install **enhanced-h264ify** in Chrome/Brave/Edge (blocks software-decoded AV1/VP9 on Intel HD 4600 so YouTube uses hardware H.264 decode).
   - Optionally install **Everything** (instant NTFS file search if you disabled `WSearch`) and tune the 840M in **MSI Afterburner**.
5. **Register ThrottleStop auto-start & finish cleanup:**
   Double-click `run_finalize_as_admin.cmd`, then reboot.

---

## Safe Tuning Reference (MSI GP60 2PE)

| Tune | Safe Starting Point | Typical Sweet Spot | Notes |
| :--- | :--- | :--- | :--- |
| **ThrottleStop CPU Core & Cache** | `-50 mV` | `-60 mV` to `-80 mV` | Test each `-10 mV` step with TS Bench (`960M`) for 0 errors before saving. |
| **ThrottleStop Intel GPU** | `-30 mV` | `-30 mV` to `-40 mV` | Reduces shared-heatsink heat during desktop and video use. |
| **MSI Afterburner 840M (`GM108`)** | `+80 MHz` Core / `+100 MHz` Mem | `+100` to `+135 MHz` Core / `+100` to `+200 MHz` Mem | Keep GPU load temps under **80 C** (pair with **NoteBook FanControl**). |

---

## Best Low-Cost Hardware Upgrades (2026)

1. **PTM7950 Phase-Change Thermal Pad + Fan/Heatsink Clean (~$5 to $10):** Eliminates thermal paste pump-out on bare-die Haswell + Maxwell chips.
2. **16 GB Dual-Channel RAM (`2x8 GB` DDR3L-1600 CL11, ~$10 to $20 used):** Replaces mismatched Flex-mode RAM with full dual-channel bandwidth for Intel HD 4600 and heavy multitasking.
3. **Cat5e/Cat6 Cable on a Gigabit Port:** Ensures the Killer E2200 runs at **1 Gbps** instead of negotiating down to 100 Mbps.
4. **Replacement Battery or Small UPS:** Prevents sudden hard power-offs from corrupting SSD data and allows safe BIOS updates.
5. **Second SSD via mSATA Slot or Optical Bay Caddy:** Easy storage expansion alongside your main 2.5" SATA SSD.

---

## Reverting Changes

To undo user-level changes, run `revert_all_tweaks.ps1`. To also restore Windows services, the `Balanced` power plan, CPU mitigations, and remove the ThrottleStop logon task, run `revert_all_tweaks.ps1` **as Administrator**.

---

## Disclaimer & License

All scripts are provided as-is under the **MIT License** (see [LICENSE](LICENSE)). Third-party tools (NVIDIA drivers, DDU, NVCleanstall, ThrottleStop, MSI Afterburner, NBFC) are not bundled in this repository; download them directly from their official publishers linked in [GP60_2PE_TOOL_GUIDE.md](GP60_2PE_TOOL_GUIDE.md).
