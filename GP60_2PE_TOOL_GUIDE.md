# MSI GP60 2PE Leopard (Haswell + GeForce 840M) Tool Setup Guide

> Keep third-party executables inside a local `tools\` folder (ignored by Git). Always download tools directly from their official sources below.

## Official Downloads

| Tool | Purpose | Official Source |
| :--- | :--- | :--- |
| **NVIDIA R580/582 Notebook Driver** | Final legacy/security driver branch for Maxwell **GeForce 840M** (Windows 10/11 64-bit DCH) | https://www.nvidia.com/en-us/drivers/ |
| **DDU (Display Driver Uninstaller)** | Cleanly wipes mismatched or legacy GPU driver remnants in Safe Mode | https://www.wagnardsoft.com/ |
| **NVCleanstall** *(optional)* | Installs Graphics Driver + PhysX only, strips telemetry, enables MSI Mode | https://www.techpowerup.com/download/techpowerup-nvcleanstall/ |
| **ThrottleStop** | Undervolts Haswell `H`/`HQ` CPUs (`i5-4200H` / `i7-4700HQ`) to drop temps 8 to 15 C | https://www.techpowerup.com/download/techpowerup-throttlestop/ |
| **MSI Afterburner** *(optional)* | Mild GeForce 840M Maxwell core/memory tuning & FPS/temp monitoring | https://www.msi.com/Landing/afterburner/graphics-cards |
| **NoteBook FanControl (NBFC)** | Custom fan curves for the MSI GP60 chassis | https://github.com/hirschmann/nbfc |
| **Everything (voidtools)** | Instant file search (great replacement if `WSearch` is disabled) | https://www.voidtools.com/ |
| **enhanced-h264ify** | Forces hardware-decoded H.264 on YouTube (blocks AV1/VP9 software decode on Intel HD 4600) | Chrome Web Store / Firefox Add-ons |

---

## Step 1: Clean-Install Final NVIDIA R580/582 Driver (DDU + Official Driver)

1. Download the latest **R580/582 Notebook WHQL** driver for **GeForce 840M** into `tools\NVIDIA_R580\`.
2. Install/extract **DDU** and unplug Ethernet / turn off Wi-Fi (keeps Windows Update from auto-installing an old driver).
3. Boot into **Safe Mode**: hold `Shift` while clicking **Restart** -> **Troubleshoot > Advanced options > Startup Settings > Restart > press 4**.
4. Run **DDU** -> select **GPU > NVIDIA** -> click **Clean and restart**.
5. Back in normal Windows (still offline):
   - **Direct Option:** Run the official R580/582 installer -> pick **NVIDIA Graphics Driver** only (skip NVIDIA App) -> **Custom (Advanced)** -> check **Graphics Driver** + **PhysX** + **Perform a clean installation**.
   - **NVCleanstall Option:** Open `NVCleanstall` -> choose **Use driver files on disk** -> select your downloaded installer -> keep **Display Driver + PhysX**, enable **Disable Telemetry** and **MSI Mode**.
6. Reconnect internet and tune **NVIDIA Control Panel**:
   - Global **Power Management Mode**: `Normal` (keeps 840M cool in `P8` when browsing)
   - Per-Game **Power Management Mode**: `Prefer Maximum Performance`
   - **Shader Cache Size**: `5 GB` or `10 GB`
   - **Texture Filtering Quality**: `Performance`

---

## Step 2: Undervolt Haswell CPU (ThrottleStop)

Extract ThrottleStop into `tools\ThrottleStop\` and run `ThrottleStop.exe` as Administrator.

1. Select **Profile 1 (Performance)** and click **FIVR**:
   - **CPU Core**: check **Unlock Adjustable Voltage** -> start at **`-50.0 mV`**.
   - **CPU Cache**: check **Unlock Adjustable Voltage** -> start at **`-50.0 mV`**.
   - Keep **Do not save voltages** selected during testing so any crash safely resets to stock.
   - Click **Apply**.
2. Stability test:
   - Run **TS Bench** (`960M`, `4 Threads` on i5-4200H or `8 Threads` on i7-4700HQ) for 5 to 10 minutes. **Errors** must remain `0`.
   - Step down in **`-10 mV`** increments (typical Haswell sweet spot is **`-60 mV` to `-80 mV`**). Back off by **`+10 mV`** if any error or freeze occurs.
   - Optional: undervolt **Intel GPU** by **`-30 mV` to `-40 mV`** and test with video playback.
3. Once stable, select **OK - Save voltages immediately**, click **OK**, and click **Turn On** on the main screen.
4. Run `run_finalize_as_admin.cmd` to register ThrottleStop as an automatic Windows logon task.

---

## Step 3: Optional GeForce 840M Tune (MSI Afterburner)

1. Install MSI Afterburner and keep GPU load temperatures under **80 C** (pair with a tuned **NBFC** fan profile).
2. Start safely at **`+80 MHz` Core Clock** and **`+100 MHz` Memory Clock** and test in a 3D workload.
3. Typical safe Maxwell `GM108` ceiling is **`+100` to `+135 MHz` Core** and **`+100` to `+200 MHz` Memory**.
