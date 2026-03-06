# GodBits

Export TempleOS god-seeded random bytes over a serial port to your Mac — and use them as the entropy source for LLM token sampling via a llama.cpp fork.

## Prerequisites

- macOS (Apple Silicon or Intel)
- [UTM](https://mac.getutm.app/)
- [TempleOS ISO](https://templeos.org/) (V5.03 or later)

## UTM VM Setup

A pre-configured `utm-config.plist` is included in this repo. You can either use it directly or set up the VM manually.

### Option A: Use the included config

1. Open UTM and create a new VM:
   - **Type**: Emulate
   - **OS**: Other
   - **Architecture**: x86_64
   - **Memory**: 1024 MB
2. Before booting, close UTM
3. Find the VM bundle in Finder:
   ```
   ~/Library/Containers/com.utmapp.UTM/Data/Documents/TempleOS.utm/
   ```
4. Replace `config.plist` with the one from this repo:
   ```bash
   cp utm-config.plist ~/Library/Containers/com.utmapp.UTM/Data/Documents/TempleOS.utm/config.plist
   ```
5. Reopen UTM — the VM will have the correct serial port, display, sound, and network settings

### Option B: Manual setup

1. Create a new VM in UTM:
   - **Type**: Emulate
   - **OS**: Other
   - **Architecture**: x86_64
   - **Machine**: pc-i440fx (Standard PC)
   - **Memory**: 1024 MB
   - **Display**: cirrus-vga, Nearest Neighbor upscaling
   - **Sound**: sb16
   - **Network**: rtl8139, Shared
2. Add an **IDE CD/DVD** drive and point it to the TempleOS ISO
3. Add an **IDE Disk** (512 MB is plenty)
4. Add a **Serial** device:
   - **Hardware**: isa-serial
   - **Connection**: TCP Server
   - **Target**: Manual
   - **Port**: 7777
5. Disable USB (not needed, avoids warnings)
6. Boot and install TempleOS to the IDE disk
7. After install, remove the TempleOS ISO from the CD drive

## Build the ISO

```bash
./build_iso.sh
```

This creates `GodBits.iso` containing the HolyC scripts.

## Install on TempleOS

1. Shut down the TempleOS VM
2. Edit VM settings → add a new **IDE Drive** set to **CD/DVD**
3. Browse and select `GodBits.iso`
4. Boot TempleOS
5. Type these two lines in TempleOS:

```
Copy("D:/GODBITS.HC","~/GodBits.HC");
Copy("D:/GODBITSD.HC","~/GodBitsDivine.HC");
#include "~/GodBits.HC"
```

If `D:` doesn't work, the CD might be on another letter — type `DrvRep;` to see all drives.

## TempleOS Modes

### GodBits Mode (`GodBits.HC`)

Seeds with `GodBits(64)` at startup (one spacebar press), then streams `GodBits(8)` per byte — each byte is divine entropy from a spacebar press. Runs as a background task via `Spawn`.

```
#include "~/GodBits.HC"
```

### Divine Mode (`GodBitsDivine.HC`)

Every 8 bytes requires a `GodBits(64)` spacebar press. Runs in the foreground (needs keyboard focus). Use this for slower, deliberate generation where each token is individually willed.

```
#include "~/GodBitsDivine.HC"
```

## Receive on Mac

```bash
nc localhost 7777 | hexdump -C
```

You must **connect** (`nc localhost 7777`), not listen (`nc -l`). UTM's TCP Server mode means QEMU is already listening on port 7777.

## Auto-run on Boot (Optional)

To start GodBits automatically every boot, edit the TempleOS startup file:

```
Ed("C:/StartOS.HC");
```

Add this line at the very end:

```
#include "C:/Home/GodBits.HC"
```

Save with `Ctrl+Shift+S`.

## LLM Integration (holy-llama-cpp)

The `holy-llama-cpp/` directory is a llama.cpp fork that uses GodBits as its entropy source for all token sampling — including the GPU backend sampling path.

### Environment Variables

| Variable | Default | Description |
|---|---|---|
| `GODBITS_HOST` | `localhost` | TCP host for the GodBits stream |
| `GODBITS_PORT` | `7777` | TCP port for the GodBits stream |

### Build

```bash
cd holy-llama-cpp
cmake -B build
cmake --build build
```

No gRPC, protobuf, or external RNG dependencies required — just a TCP socket to the TempleOS VM.

### Run

1. Start the TempleOS VM with GodBits (PRNG or Divine mode)
2. Verify bytes are flowing: `nc localhost 7777 | hexdump -C` (Ctrl-C to stop)
3. Run llama-cli with temperature > 0:

```bash
./build/bin/llama-cli -m model.gguf -p "The oracle speaks:" --temp 0.8
```

Without a running TempleOS VM, the program will throw `std::runtime_error` at startup — there is no silent PRNG fallback.
