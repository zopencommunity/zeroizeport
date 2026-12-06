# Patches for zeroize (z/OS support)

## PR1.patch
Adds s390x-ibm-zos (z/OS) support so the crate cross-compiles with IBM's
cross rustc (Rust LOP->z/OS flow):

- libc: new src/unix/zos + src/new/zos modules (bindings for z/OS USS/LE),
  wired into the platform cfg tables; version bumped 0.2.186 -> 0.2.191 to
  satisfy downstream semver requirements.
- zeroize: optimization barrier uses core::hint::black_box on z/OS
  (the cross rustc cannot emit inline asm for z/OS - no HLASM on LoP).
- getrandom: use_file (/dev/urandom) backend for z/OS + errno via __errno().
- socket2: z/OS excluded from ip_mreqn/IP_RECVTOS (not on z/OS); IovLen is
  c_int (z/OS msg_iovlen is int); multicast cfg gating.
- mio: poll(2) selector + pipe waker for z/OS (z/OS has no epoll); accept()
  + fcntl fallbacks instead of accept4.
- tokio: ucred stub (no SO_PEERCRED on z/OS); Send workarounds for z/OS
  std::fs ReadDir/DirEntry (raw DIR* pointers, not Send in IBM's std).

Verified: cargo build for target s390x-ibm-zos with IBM cross rustc
(GSA rustcross v186, 260610) - see the port buildenv (pure-mode
cross-compile verification via the zopen Rust cross framework).
