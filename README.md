# EC-002 evidence bundle

> **Read the lab note: [LABNOTE.md](LABNOTE.md)** -- what this repo demonstrates, in 400 words.

Receipts for [LABNOTE.md](LABNOTE.md): a modern-toolchain reproduction of a known SwiftUI footgun.

A missing member-access dot in a SwiftUI modifier chain is easy to assume away as a compile-time-only defect that could never cause a runtime crash. These files reproduce the opposite, on a recorded toolchain: inside `var body`, the dotless call compiles via implicit `self` and the rendered binary dies from infinite recursion.

## Provenance

```text
CI repo:      blacktrace-hq/kruc-ec002 (private), commit 3b2768db1a8b59cf452ada1eb7188820509914d8
Actions run:  31994491976
runner image: macos26 / version 20260728.0273.1
os:           macOS 26.5.2 (25F84)
xcode:        26.6 (17F113)
swift:        Apple Swift version 6.3.3 (swiftlang-6.3.3.1.3 clang-2100.1.1.101)
```

## Files and SHA-256

The hashes below were printed by the CI run itself (see `kruc-ec002-run3-receipt.log`, Provenance step) and the files in `ec002/` here are byte-identical to them.

```text
95fdd8d02a2a32392baaa9178078667d88afe577fbb65fb2822d03f840868038  ec002/test_a_plain_scope.swift
319d59acb72dffc1560ad3eb65d0a79e549f99a808102b7a65e1dacd89269b29  ec002/test_b_view_body.swift
8d315d84fe8f983dd357a4dbfc72c12578f8a584d6dd0c5d165979817f51e60f  ec002/test_c_runtime.swift
```

## Results

```text
TEST A  plain @ViewBuilder scope   swiftc exit 1   error: cannot find 'disabled' in scope
TEST B  inside var body            swiftc exit 0   compiled, no diagnostics
TEST C  Test B shape, executed     compile exit 0, runtime SIGSEGV (exit 139)
        crash reporter recursion detection: depth 4905, ~43,900 frames elided,
        keyFrame: static ModifiedContent<>._makeViewList(view:inputs:)
```

## Contents

- `ec002/` -- the three test sources, exactly as compiled by the run
- `ec002.yml` -- the workflow that produced the run
- `kruc-ec002-run3-receipt.log` -- the complete Actions log (`gh run view --log`), including the full `.ips` crash report head with thread state and recursion info
- `ec002-receipt-excerpt.txt` -- cropped plain-text excerpt of the same log
- `ec002-receipt.png` -- the excerpt rendered as an image

## Reproduce

On any Mac (or macOS CI runner) with Xcode installed:

```bash
swiftc -typecheck ec002/test_a_plain_scope.swift   # expect: rejected
swiftc -typecheck ec002/test_b_view_body.swift     # expect: compiles
swiftc -parse-as-library -o ec002c ec002/test_c_runtime.swift && ./ec002c   # expect: segfault
```

Prior art: the Swift Forums documented the same footgun in 2020 -- [dotless `padding()` inside body compiles, then blanks or crashes at runtime](https://forums.swift.org/t/in-swiftui-view-body-accidentally-put-padding-all-by-itself-no-dot-in-front-it-compiles-fine-but-preview-doesnt-work-run-show-blank-screen-or-crash/38452).

It's always the vectors.
