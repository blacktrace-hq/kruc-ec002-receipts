// EC-002 TEST A
// The article's illustrative snippet, dot removed, in a plain scope
// (a free @ViewBuilder function -- no enclosing View instance).
// Expected: compile error -- cannot find 'disabled' in scope.

import SwiftUI

@ViewBuilder
func confirmButton(isSubmitting: Bool, confirmOrder: @escaping () -> Void) -> some View {
    Button("Confirm") {
        confirmOrder()
    }
    disabled(isSubmitting)
}
