// EC-002 TEST C
// Compile AND execute the Test B shape. If it compiles, evaluate the body
// once (to show the self-wrapping type) and then force a real render pass
// with ImageRenderer. If the missing dot causes infinite recursion, the
// process dies here at RUNTIME -- which is the boundary the article says
// cannot be crossed.

import SwiftUI

struct ConfirmView: View {
    @State private var isSubmitting = false

    func confirmOrder() {}

    var body: some View {
        Button("Confirm") {
            confirmOrder()
        }
        disabled(isSubmitting)
    }
}

@main
@MainActor
struct Runner {
    static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        print("STEP 1: binary launched -- the missing dot COMPILED")
        let once = ConfirmView().body
        print("STEP 2: body evaluated once, static type:")
        print("        \(type(of: once))")
        print("STEP 3: forcing a full render via ImageRenderer...")
        let renderer = ImageRenderer(content: ConfirmView())
        let image = renderer.nsImage
        print("STEP 4: render completed WITHOUT crash: \(image == nil ? "nil image" : "image \(image!.size)")")
    }
}
