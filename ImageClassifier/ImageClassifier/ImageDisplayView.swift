import SwiftUI
import UIKit

struct ImageDisplayView: View {
    let image: UIImage

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .accessibilityLabel(Text("Selected photo"))
    }
}



