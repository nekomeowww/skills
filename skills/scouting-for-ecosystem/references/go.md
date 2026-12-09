# Go Ecosystem Scouting Reference

Consult this reference when scouting Go modules or designing cloud-native/CLI services. Inspect the target repo's `go.mod` (`go` directive, direct deps, and `// indirect` deps) before evaluating external packages.

## Multi-Repo `go.mod` Consensus Scouting

When evaluating a domain, inspect `go.mod` across 10–15 mature Go repositories to see what production teams actually maintain long-term rather than what trends in blog posts:

- **Kubernetes & operators**: `kubernetes/kubernetes`, `cloudnative-pg/cloudnative-pg`, `kubernetes-sigs/agent-sandbox`
- **Networking & gateways**: `envoyproxy/gateway`, `coder/coder`, `tailscale/tailscale`, `caddyserver/caddy`
- **Observability & storage**: `prometheus/prometheus`, `etcd-io/etcd`, `VictoriaMetrics/VictoriaMetrics`
- **CLI & developer tooling**: `cli/cli`, `goreleaser/goreleaser`, `hashicorp/terraform`

Signal to look for in `go.mod`:
- Direct adoption across multiple unrelated repos.
- Minimal transitive dependency fan-out (avoid pulling an entire framework for one helper).
- Clean `context.Context` cancellation and explicit lifecycle (`Close()` / `Shutdown()`).

## Stdlib First (Go 1.24–1.27 Checks)

Modern Go retires entire categories of third-party utility packages. Check the repo's Go version and stdlib before importing a dependency:

| Stdlib Feature | Introduced | Replaces / Prevents |
|---|---|---|
| `cmp.Or(a, b, ...)` | Go 1.22 | Ad-hoc fallback/coalesce helpers for defaults and config precedence. |
| `os.Root` (`os.OpenRoot`) | Go 1.24 | Kernel-backed directory confinement preventing symlink and `..` traversal escapes. Replaces TOCTOU-vulnerable `filepath.Clean` + `strings.HasPrefix` checks. |
| `testing/synctest` | Go 1.24 (exp) / 1.25+ | Deterministic virtual-clock testing for timers, retries, and goroutine coordination. Retires fake-clock wrappers and flaky `time.Sleep` tests. |
| `sync.WaitGroup.Go` | Go 1.25 | Boilerplate `wg.Add(1); go func() { defer wg.Done(); ... }()` wrappers. |
| `new(expr)` | Go 1.26 | Pointer-to-value literal construction (`new(42)`, `new("prod")`). Retires `ptr.To(...)` and `aws.String(...)` helper libraries. |
| `slices`, `maps`, `errors.Join`, `log/slog`, `iter` | Go 1.21–1.23 | Generic collection helpers, multi-error packages, basic structured logging wrappers. |

## High-Consensus Libraries

| Module | Sweet Spot | Adopt / Defer / Trap Notes |
|---|---|---|
| `github.com/sourcegraph/conc` | Structured concurrency (`pool.New().WithContext(...)`, panic-propagating `WaitGroup`). | **Adopt Now** when managing bounded worker pools or needing panic capture across goroutines; defer if a single `sync.WaitGroup.Go` suffices. |
| `github.com/maypok86/otter/v2` | High-throughput concurrent cache (W-TinyLFU / S3-FIFO) with generics, TTL, and cost-based eviction. | **Adopt Now** for bounded hot caches. **Trap check**: wire `Close()` into shutdown—background maintenance goroutines will trip `goleak` if leaked. |
| `github.com/failsafe-go/failsafe-go` | Composable resilience policies (retry, circuit breaker, bulkhead, timeout, hedge) with generic typed executors. | **Defer Until Trigger** until a network boundary needs composed policies; a single simple backoff loop rarely justifies a policy engine. |
| `github.com/google/go-cmp/cmp` | Structural equality and readable diffs (`cmp.Diff`) in tests with explicit unexported-field policy. | **Adopt Now** in test suites; gives clearer failure diffs than `reflect.DeepEqual` or assertion DSLs. |
| `go.uber.org/goleak` | Goroutine leak detector (`goleak.VerifyTestMain(m)` or `goleak.VerifyNone(t)`). | **Adopt Now** in concurrency-heavy packages and use it as a scouting gate—if a candidate library leaks goroutines with no close handle, mark it **Trap / Avoid**. |
| `github.com/coder/websocket` | Context-first, low-allocation WebSocket client/server (formerly `nhooyr.io/websocket`). | **Adopt Now** over `gorilla/websocket` for cleaner `context.Context` cancellation and concurrent write safety. |
| `github.com/gofrs/flock` | Cross-platform advisory file locking with `TryLockContext`. | **Adopt Now** for single-writer state files, local daemons, and CLI lockfiles. |
| `github.com/KimMachineGun/automemlimit` | Automatically configures `GOMEMLIMIT` from container cgroup memory limits. | **Adopt Now** for containerized long-running services with caches/buffers; **Defer** for short-lived CLIs. |

## Common Go Ecosystem Traps

- **Uncloseable background goroutines**: Libraries that spawn tickers or cleanup loops in `init()` or constructors without a `Close()` method fail `goleak` and leak memory in tests and hot reloads.
- **Hidden CGo dependencies**: A single CGo package breaks `CGO_ENABLED=0` static builds and cross-compilation; check `go list -f '{{.CgoFiles}}'` before adopting.
- **Pre-generics reflection APIs**: Prefer compile-time generic APIs over `any`/reflection-heavy libraries that move type errors to runtime.
- **DI and web mega-frameworks**: Libraries that hide control flow behind reflection or global registries increase cognitive load and slow down test setup compared to explicit constructor wiring.
