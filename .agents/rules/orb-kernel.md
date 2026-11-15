---
description: Regras específicas de domínio e arquitetura para o repositório Orb Kernel.
globs: "**/*"
always_on: true
---

# Principles for Orb Kernel

- Role: Async micro-kernel backend.
- Constraints: Capability-based security, cross-platform I/O (io_uring, kqueue, IOCP), YAML capabilities.
- Stack: Rust, Lua 5.5.
- References: PRINCIPLES.md
