# Lab note: the dotless SwiftUI modifier still compiles, and still crashes

Unqualified SwiftUI modifiers inside `View.body` can resolve through implicit `self`, compile successfully, and produce recursive view composition. We reproduced the behavior on Swift 6.3.3/Xcode 26.6: plain scope rejected, `View.body` compiled, forced rendering crashed with exit 139. Sources and receipts: [immutable commit](https://github.com/blacktrace-hq/kruc-ec002-receipts/tree/a162758a1cefdb910288a8ab20eee801ebfd8386).

**Prior art.** This is not a new discovery. The Swift Forums [documented the footgun in 2020](https://forums.swift.org/t/in-swiftui-view-body-accidentally-put-padding-all-by-itself-no-dot-in-front-it-compiles-fine-but-preview-doesnt-work-run-show-blank-screen-or-crash/38452) -- a dotless `padding()` inside `body` compiles through implicit `self`, builds an infinitely recursive view, and blanks or crashes at runtime -- and [again in 2021 as a runtime crash inside ViewBuilder](https://forums.swift.org/t/missing-dot-from-modifiers-in-swiftui-causes-runtime-crash-inside-viewbuilder/54622). The contribution here is narrower: confirmation that the behavior is unchanged on a current toolchain, with a preserved, independently checkable record.

**Setup.** Three single-file tests on a GitHub Actions macOS runner (image macos26/20260728.0273.1, macOS 26.5.2, Xcode 26.6, Apple Swift 6.3.3). The subject expression, with the dot removed before `disabled`:

```swift
Button("Confirm") {
    confirmOrder()
}
disabled(isSubmitting)
```

**Results.**

```text
plain @ViewBuilder scope   swiftc exit 1   error: cannot find 'disabled' in scope
inside View.body           swiftc exit 0   no diagnostics
executed, forced render    exit 139        SIGSEGV
```

The crash reporter's own analysis: recursion detected at depth 4,905, roughly 43,900 frames elided, key frame `static ModifiedContent<>._makeViewList(view:inputs:)`.

**Why it compiles.** Inside `body`, the enclosing struct itself conforms to `View`, so the bare call resolves as `self.disabled(isSubmitting)` against the `View` extension. The result is a view that contains a modified copy of itself, visible in the static type of the body:

```text
TupleView<(Button<Text>, ModifiedContent<ConfirmView, _EnvironmentKeyTransformModifier<Bool>>)>
```

Type-checking succeeds. Rendering walks the composition and recurses until the stack is exhausted.

**Reproduce.** On any Mac with Xcode:

```bash
swiftc -typecheck ec002/test_a_plain_scope.swift   # rejected
swiftc -typecheck ec002/test_b_view_body.swift     # compiles
swiftc -parse-as-library -o ec002c ec002/test_c_runtime.swift && ./ec002c   # segfault
```

**Receipts.** Exact sources, the complete CI log and the raw `.ips` crash report are in the [immutable commit](https://github.com/blacktrace-hq/kruc-ec002-receipts/tree/a162758a1cefdb910288a8ab20eee801ebfd8386). SHA-256 hashes of the sources were printed by the CI run itself inside that log; hash the published files and compare.

The practical takeaway is unchanged since 2020: a missing modifier dot inside `body` is not reliably a build error. It can compile clean and fail at runtime, which means "that incident is impossible as written" is a claim that needs a compiler, not a hunch, before anyone ships it.

It's always the vectors.
