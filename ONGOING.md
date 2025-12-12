# Nix Flake Implementation - Remaining Tasks

## Goal
Create a `flake.nix` for Handy that enables NixOS+Flakes users to:
1. Build and install Handy from source via `nix profile install github:cjpais/Handy`
2. Use a dev shell via `nix develop`
3. Benefit from Cachix binary cache (free 5GB for OSS) to skip building

## What Was Done

### Research
- Reviewed [NixOS Wiki - Tauri](https://wiki.nixos.org/wiki/Tauri)
- Analyzed [tauri-flake](https://github.com/ahkohd/tauri-flake), [build_tauriapp_nix](https://github.com/litchipi/build_tauriapp_nix), [tauri-zknotes](https://github.com/bburdette/tauri-zknotes)
- Identified all Linux dependencies from BUILD.md and Cargo.toml
- Computed VAD model hash (silero_vad_v4.onnx)

### Implementation Decisions
- **Platforms**: Linux only (x86_64-linux, aarch64-linux) - macOS has Swift/NSPanel deps that complicate builds
- **Build approach**: `rustPlatform.buildRustPackage` with `cargoLock.lockFile`
- **VAD model**: Bundled via `fetchurl` during build
- **Vulkan**: Included for GPU-accelerated Whisper
- **Cachix cache name**: `handy`

### Package Structure
- Uses `cargo-tauri` from nixpkgs to build
- Frontend built with `bun install && bun run build`
- Wraps binary with `WEBKIT_DISABLE_DMABUF_RENDERER=1` and `LD_LIBRARY_PATH` for GTK/Vulkan
- Installs desktop file and icon

## Status
Flake structure complete, needs hash computation and testing on Linux.

## Files Created
- `flake.nix` - Main entry
- `nix/package.nix` - Package derivation (has placeholder hashes)
- `nix/shell.nix` - Dev shell
- `.github/workflows/nix-build.yml` - CI with Cachix

## TODO

### 1. Compute Git Dependency Hashes
Run `nix build` - it will fail with hash mismatches. Extract correct hashes from error output.

Update these in `nix/package.nix`:
```nix
outputHashes = {
  "rdev-0.5.0-2" = "sha256-???";
  "vad-rs-0.1.5" = "sha256-???";
  "rodio-0.20.1" = "sha256-???";
};
```

### 2. Test Build
```bash
nix build --print-build-logs
```

Fix any build errors (missing deps, path issues, etc).

### 3. Test Dev Shell
```bash
nix develop
bun tauri dev
```

### 4. Setup Cachix (Optional)
```bash
# Create cache at https://app.cachix.org
cachix create handy

# Test push
nix build
cachix push handy ./result

# Add CACHIX_AUTH_TOKEN to GitHub repo secrets
```

### 5. Test Installation
```bash
nix profile install .
handy
```

## Potential Issues to Watch

- **bun install** - May need `--no-save` or network access during build
- **cargo-tauri version** - Ensure nixpkgs has Tauri 2.x compatible version
- **GTK/WebKit runtime** - May need additional `wrapProgram` flags
- **Vulkan** - GPU detection might need env vars

## References
- [NixOS Wiki - Tauri](https://wiki.nixos.org/wiki/Tauri)
- [nixpkgs Rust docs](https://github.com/NixOS/nixpkgs/blob/master/doc/languages-frameworks/rust.section.md)
- [Cachix docs](https://docs.cachix.org/getting-started)
