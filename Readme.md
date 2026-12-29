# SystemVerilog Learning Lab

A Docker-based environment for editing and simulating SystemVerilog designs, inspecting waveforms, linting RTL, and viewing RTL schematics. The host needs Docker and GNU Make; the toolchain runs in the `sv-course` container.

## Install the environment

### 1. Install host requirements

Install Docker Engine or Docker Desktop and GNU Make for your operating system. Start Docker before continuing. GUI targets (`wave` and `rtl`) also need a working Linux desktop display; the Makefile supports native Linux X11/XWayland and WSL2 with WSLg.

<details>
<summary><strong>Windows (WSL2 + Docker Desktop + GNU Make)</strong></summary>

1. **Install WSL2 with Ubuntu:**
   Open **PowerShell as Administrator** and run:
   ```powershell
   wsl --install
   ```
   Restart your computer when prompted. After rebooting, open **Ubuntu** from the Start menu and create your Linux username and password.

   *(Confirm WSL2 is active by running `wsl -l -v` in PowerShell; Ubuntu should show `VERSION 2`.)*

2. **Install Docker Desktop:**
   - Download and install [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop/).
   - Open Docker Desktop and go to **Settings → General**, then make sure **Use the WSL 2 based engine** is enabled.
   - Go to **Settings → Resources → WSL Integration**, enable integration for **Ubuntu**, and click **Apply & Restart**.

3. **Install GNU Make (and Git) inside Ubuntu (WSL2):**
   Open your **Ubuntu** terminal and run:
   ```sh
   sudo apt update
   sudo apt install -y make git
   ```

4. **Verify everything works in Ubuntu (WSL2):**
   ```sh
   docker --version
   make --version
   ```

</details>

<details>
<summary><strong>Ubuntu / Native Linux (Docker Engine + GNU Make)</strong></summary>

1. **Install GNU Make, Git, and prerequisites:**
   ```sh
   sudo apt update
   sudo apt install -y ca-certificates curl make git
   ```

2. **Add Docker's official repository and install Docker Engine:**
   ```sh
   sudo install -m 0755 -d /etc/apt/keyrings
   sudo curl -fsSL [https://download.docker.com/linux/ubuntu/gpg](https://download.docker.com/linux/ubuntu/gpg) -o /etc/apt/keyrings/docker.asc
   sudo chmod a+r /etc/apt/keyrings/docker.asc

   echo \
     "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] [https://download.docker.com/linux/ubuntu](https://download.docker.com/linux/ubuntu) \
     $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
     sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

   sudo apt update
   sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
   ```

3. **Allow running Docker without `sudo`:**
   ```sh
   sudo usermod -aG docker "$USER"
   newgrp docker
   ```
   *(Log out and back in if `docker` still asks for permissions in other terminals.)*

4. **Verify everything works:**
   ```sh
   docker --version
   make --version
   ```

</details>

### 2. Set up the environment (run once on the host)

Clone this repository, build the Docker image, and install the `sv-env` command:

```sh
git clone [https://github.com/PrasannahRam/systemverilog-environment](https://github.com/PrasannahRam/systemverilog-environment)
cd systemverilog-environment
make build
make install
source ~/.bashrc
```

`make build` creates the local `sv-course` Docker image, and `make install` adds the `sv-env` function to `~/.bashrc`. Once installed, the environment is ready to use from any directory on your machine. (If `sv-env` is already in `~/.bashrc`, `make install` reports that and skips adding a duplicate.)

### Start a project

Go to any project directory, enter the container, and initialize the folder structure:

```sh
cd /path/to/your-project
sv-env enter
make init
```

Inside the container, your project is mounted at `/workspace` alongside the read-only `Makefile` from `SV_Course`, and `make init` creates `src/`, `tb/`, and `linkers/`. You are now ready to run `make comp`, `make sim`, `make wave`, `make rtl`, and `make clean`.
## Common workflow

From the container shell, run a simulation using a design's file-list name:

```sh
make sim FILE=n_bit_fa
```

Open a GTKWave window after a traced simulation:

```sh
make wave FILE=n_bit_fa
```

Lint the RTL without compiling or running its testbench:

```sh
make comp FILE=n_bit_fa
```

Generate and open an RTL schematic:

```sh
make rtl FILE=n_bit_fa
```

Use `make clean` to remove generated build and visualization files (see the target reference below for exactly what it removes).

## Make targets and options

| Command | Run it | Purpose |
| --- | --- | --- |
| `make build` | Host | Build the `sv-course` Docker image. |
| `make enter` | Host | Start the interactive container with the current directory mounted at `/workspace`. |
| `make install` | Host | Add the `sv-env` function to `~/.bashrc`, if it is not already present. Source the file to make the function available in the current shell. |
| `make init [DIR=path]` | Host or container | Create `src/`, `tb/`, and `linkers/` under `DIR`; defaults to the current directory. |
| `make sim FILE=name` | Container | Compile and run the `<name>_tb` testbench using `linkers/<name>.f`. |
| `make wave FILE=name` | Container | Compile and run with tracing, then open `waveform.vcd` in GTKWave. The testbench must call `$dumpfile` and `$dumpvars`. |
| `make comp FILE=name` | Container | Lint the RTL top module named `<name>` using the RTL-only sources from `linkers/<name>.f`. A testbench is not needed for this target. |
| `make rtl FILE=name [MOD=module] [FLAT=1]` | Container | Generate a DOT and SVG schematic under `rtl/`, then open the DOT in xdot. By default, keep hierarchy and show the top module with submodules as blocks. |
| `make clean` | Host or container | Remove `obj_dir/`, the entire `rtl/` directory, and `waveform.vcd`. Any files kept in `rtl/` are removed too. |

`FILE` is required for `sim`, `wave`, and `rtl`. `comp` also needs `FILE` to select `linkers/<name>.f`, although the Makefile does not currently print its own missing-`FILE` error for that target. Simulation and waveform targets expect the testbench top module to be named `<name>_tb`. The `rtl` target expects the design top module to be named `<name>`.

RTL schematic options:

```sh
make rtl FILE=cpu                 # Show top-level hierarchy
make rtl FILE=cpu MOD=processor   # Show processor and its descendants
make rtl FILE=cpu FLAT=1          # Flatten hierarchy in the Yosys schematic
```

`MOD` changes the selected module and output basename. `FLAT=1` omits Yosys's `--keep-hierarchy` option. Both options can be combined.

`DIR` is used by `enter` to choose which host directory is mounted at `/workspace`; it defaults to the directory where Make is run. For example, `make enter DIR=/path/to/project` mounts that directory. The `sv-env` helper sets `DIR` to the host shell's current directory.

## Repository layout

```text
.
├── Dockerfile          # Container toolchain and setup
├── Makefile            # Environment, simulation, lint, and schematic commands
├── src/                # SystemVerilog designs
├── tb/                 # Simulation testbenches
├── linkers/            # Source lists used by simulation, lint, and schematics
├── rtl/                # Generated schematic DOT/SVG files
└── Readme.md           # Project guide
```

Current examples:

| Design | RTL | Testbench | File list |
| --- | --- | --- | --- |
| Full adder | `src/full_adder.sv` | `tb/full_adder_tb.sv` | `linkers/full_adder.f` |
| N-bit full adder | `src/n_bit_fa.sv` plus `src/full_adder.sv` | `tb/n_bit_fa_tb.sv` | `linkers/n_bit_fa.f` |
| ALU | `src/alu.sv` | `tb/alu_tb.sv` | `linkers/alu.f` |
| Counter | `src/counter.sv` | `tb/counter_tb.sv` | `linkers/counter.f` |
| FIR | `src/fir.sv` | `tb/fir_tb.sv` | `linkers/fir.f` |

## Add an example

For an example named `counter`:

1. Put the design in `src/counter.sv` and name its top module `counter`.
2. Add `tb/counter_tb.sv` with a testbench top module named `counter_tb`. Add `$dumpfile("waveform.vcd")` and `$dumpvars(...)` if you want waveform output.
3. Create `linkers/counter.f` with one source path per line, including the design's dependencies and testbench, for example:

   ```text
   src/counter.sv
   src/clock_divider.sv
   tb/counter_tb.sv
   ```

4. From the container, run `make sim FILE=counter`, `make wave FILE=counter`, `make comp FILE=counter`, or `make rtl FILE=counter`.

The simulation and waveform targets use the full file list. The lint and schematic targets filter testbench entries out of that list, so include all RTL dependencies there. Keep the design top module equal to `FILE` and the testbench top equal to `<FILE>_tb` to match the Makefile conventions.

## Tool notes

- Verilator compiles the selected sources into a native executable. The Makefile enables binary execution and timing support; simulation also enables tracing.
- GTKWave reads `waveform.vcd`. The filename is shared, so run one example at a time. The `wave` target uses `--assert`; `sim` does not add that flag.
- `rtl` uses Yosys with the Slang plugin to read the RTL-only file list, then runs hierarchy, process lowering, and optimization passes. Graphviz creates the SVG, and xdot opens the DOT file. Yosys supports a subset of SystemVerilog, so some constructs may need changes for this flow.
- The project directory is bind-mounted, and the container runs with the host user's UID and GID so edits and generated files are available in the checkout without being owned by root.
- The GUI forwarding in the Makefile handles WSL2/WSLg and native Linux X11/XWayland. Other host display setups may need different environment variables or mounts.
- The examples are for learning; expand their checks before relying on them for hardware verification.
