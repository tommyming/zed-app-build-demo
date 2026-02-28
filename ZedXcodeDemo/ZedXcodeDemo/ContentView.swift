import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "hammer.fill")
                .font(.system(size: 40))
                .foregroundStyle(.blue)

            Text("Hello from Zed + Xcodebuild")
                .font(.headline)

            Text("Use Zed Tasks: Build, Run, Test")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}
