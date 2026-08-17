// EC-002 TEST B
// The same missing dot, but where a Confirm button actually lives in a
// fintech app: inside `var body` of a View. Here `disabled(isSubmitting)`
// can resolve as `self.disabled(isSubmitting)` via implicit self, because
// the enclosing struct itself conforms to View.
// Question under test: does the compiler reject this, or does it compile?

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
