# Rust Ecosystem Scouting Reference

Consult this reference when scouting Rust crates or systems tooling. Always inspect the project's `Cargo.toml`, `Cargo.lock`, and `cargo tree` first so you know which async runtime, error crate, and foundational crates are already in the graph.

## Peer-Repo Manifest Baseline

Inspect real `Cargo.toml` files across mature production repos matching your domain:

- **CLI & FS tooling**: `ripgrep`, `fd`, `bat`, `starship`, `uv`, `ruff`, `nushell`
- **Terminals & multiplexers**: `alacritty`, `wezterm`, `zellij`, `helix`
- **Networking & async**: `tokio`, `hyper`, `quinn`, `iroh`, `linkerd2-proxy`
- **Storage & virtual FS**: `opendal`, `virtiofsd`, `mountpoint-s3`

## Domain Catalog

### PTY & Process Trees

| Crate | Sweet Spot | Trade-offs & Footguns |
|---|---|---|
| `portable-pty` | Cross-platform (Unix + Windows ConPTY) PTY management, battle-tested in WezTerm. | Synchronous I/O (wrap in dedicated thread / `spawn_blocking`); larger transitive tree. |
| `pty-process` | Lean, Unix-first async (`tokio`) PTY wrapper with minimal dependencies. | Unix-only; pair with a Windows backend behind an internal trait if cross-platform is required. |
| `conpty-oxide` | Focused Windows ConPTY binding when splitting Unix and Windows backends cleanly. | Windows-only; validate resize and EOF teardown behavior on your target Windows build. |
| `process-wrap` | Cross-platform process-tree teardown (`ProcessGroup` on Unix, `JobObject` on Windows). | Prevents orphaned grandchild processes on drop/cancel; prefer over raw `Command::kill()`. |
| `terminfo` | Queries system terminfo capability databases cleanly. | Use instead of hardcoding terminal escape sequences or assuming `xterm-256color`. |

### Terminal Emulation (VT Parsers & Screen Grids)

| Crate | Sweet Spot | Trade-offs & Footguns |
|---|---|---|
| `vt100` | Compact, ergonomic VT100/xterm grid with `screen().state_formatted()` for fast snapshot serialization. | Slower upstream cadence and partial coverage of newer Kitty/OSC extensions; check if a maintained fork is needed. |
| `avt` | Clean pure-Rust VT parser suited for terminal recording/playback. | **Trap for live muxes**: verify full-screen snapshot serialization—missing `state_formatted()`-style output forces you to hand-roll escape diffing. |
| `alacritty_terminal` | High-performance grid and VTE parser battle-tested at scale. | API is shaped around Alacritty's event loop and config structs; wrap behind a narrow internal facade. |
| `wezterm-term` | Broadest modern protocol support (Sixel, Kitty graphics, hyperlinks, bidi). | Heavy workspace dependency footprint; defer unless rich modern terminal extensions are a hard requirement. |
| `libghostty-vt` | Fast, spec-accurate VT engine backed by Ghostty's Zig/C library. | **Toolchain trap**: introduces a Zig build chain and C FFI boundary. Defer until VT spec fidelity or throughput proves pure-Rust crates insufficient. |

### Filesystem, Paths, Confinement, Watching & Caching

| Crate | Sweet Spot | Trade-offs & Footguns |
|---|---|---|
| `cap-std` | Capability-based `Dir` handles that prevent symlink and `..` traversal escapes across platforms. | Changes how paths are threaded (`&Dir` + relative path); adopt early at security boundaries. |
| `rustix` | Safe, direct POSIX/Linux syscalls (`openat2` + `RESOLVE_BENEATH`, `ioctl`, `flock`) without `libc` boilerplate. | Lower-level than `cap-std`; ideal for Linux-specific confinement or zero-overhead syscall wrappers. |
| `camino` | UTF-8 `Utf8Path` / `Utf8PathBuf` when JSON, RPC, or UI layers require valid UTF-8 paths. | Rejects non-UTF-8 OS filenames at the boundary—confirm that matches your contract. |
| `dunce` | Strips Windows `\\?\` verbatim UNC prefixes from `std::fs::canonicalize` results. | Prevents breaking external Windows tools and CLI output; tiny zero-overhead win on Windows. |
| `fs-err` | Drop-in `std::fs` replacement that attaches the failing path to every `io::Error`. | Almost always an immediate adopt over raw `std::fs` when human-readable error messages matter. |
| `globset` | Compiled multi-glob matching from `ripgrep`. | Fast and exact; use for filter rules instead of ad-hoc regex translation. |
| `ignore` | Parallel directory walker honoring `.gitignore`, `.ignore`, and hidden-file rules. | Handles edge cases (nested ignores, symlinks, git worktrees) that hand-rolled walkers miss. |
| `notify-debouncer-full` | Coalesces bursts, pairs renames, and tracks file IDs on top of `notify`. | Prefer over raw `notify`, which emits noisy, platform-divergent duplicate events. |
| `quick_cache` | Low-overhead concurrent in-memory cache (S3-FIFO/CLOCK-Pro) with minimal lock contention. | Great default for hot synchronous/async lookups when TTL/TTI machinery is unnecessary. |
| `moka` | Feature-rich concurrent cache (TinyLFU, TTL/TTI, async weighers, `try_get_with` stampede protection). | **Eviction/overhead trap**: heavier maintenance machinery than `quick_cache`; verify TinyLFU fits your access pattern (e.g., scan resistance vs. strict LRU). |
| `reflink-copy` | Copy-on-write file clones on APFS/Btrfs/XFS with transparent regular-copy fallback. | Big win for workspace/artifact snapshots; check fallback semantics on cross-device copies. |

### Virtual Filesystems & Storage Backends

| Crate / Repo | Sweet Spot | Trade-offs & Footguns |
|---|---|---|
| `fuser` | Mature synchronous FUSE bindings for Linux/macOS. | Synchronous callbacks require a thread pool for concurrent I/O; macOS requires macFUSE/FUSE-T. |
| `rfuse3` | Async FUSE3 (`tokio`/`async-io`) for high-concurrency Linux mounts. | Linux-focused; evaluate kernel FUSE3 availability in target environments. |
| `nfsserve` | Pure-Rust userspace NFSv3 server. | Mounts natively on macOS/Linux without kernel FUSE extensions; watch NFSv3 caching/stat staleness. |
| `dav-server-rs` | Userspace WebDAV server for driverless cross-platform mounts. | HTTP semantics add latency for metadata-heavy workloads (e.g., `git status`). |
| `opendal` | Unified async storage layer (`Operator` + composable `Layer`s) across FS, S3, GCS, etc. | Also a gold-standard reference for trait + middleware layer architecture in Rust. |
| `virtiofsd` (repo) | Reference for Linux fd-based confinement, `openat2`, and sandboxed passthrough FS. | Study its security model and syscall discipline rather than depending on it directly. |
| `mountpoint-s3` (repo) | Reference for high-throughput FUSE read caching, prefetching, and backpressure. | Study its prefetch/eviction design when building remote-backed mounts. |

### Stream Multiplexing & Transport

| Crate | Sweet Spot | Trade-offs & Footguns |
|---|---|---|
| `quinn` | Pure-Rust QUIC (`tokio`): native stream multiplexing, built-in TLS 1.3, no TCP head-of-line blocking. | Requires UDP reachability; plan a fallback if corporate firewalls block UDP. |
| `iroh` | P2P QUIC built on `quinn` with NAT hole-punching, relay fallback, and key-based addressing. | Adds discovery/relay topology; adopt when direct peer connectivity across NATs is required. |
| `h2` | Battle-tested HTTP/2 framing and flow control over TCP/TLS proxies. | Best when traversing standard HTTP proxies/load balancers; inherits TCP head-of-line blocking. |
| `yamux` | Lightweight stream mux over any `AsyncRead + AsyncWrite` byte stream (SSH, Unix socket, WebSocket). | Shares one underlying stream's flow control; tune receive windows to avoid starvation under mixed large/small streams. |
| `russh` | Pure-Rust async SSH client and server. | Eliminates shelling out to `openssh`; audit cipher/key-exchange defaults against your security policy. |
