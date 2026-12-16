//  MKRefreshableExample.swift
//  Created by Fushanshui

import SwiftUI
import UIKit
import MKRefreshable

@main
struct MKRefreshableExample: App {
    var body: some Scene {
        WindowGroup { MKDemoView() }
    }
}

struct MKDemoView: View {
    @State private var count = 20
    var body: some View {
        VStack(spacing: 20) {
            Text("MKRefreshable").font(.headline)
            ScrollView {
                LazyVStack {
                    ForEach(1...count, id: \.self) { index in
                        Text("条目 \(index)").frame(maxWidth: .infinity).padding()
                        Divider()
                    }
                }
            }
            .scrollRefresh(header: .normal { finish in
                Task { @MainActor in
                    defer { finish() }
                    try? await Task.sleep(for: .milliseconds(550))
                    count = 20
                }
            }, footer: .autoNormal { finish in
                Task { @MainActor in
                    defer { finish() }
                    try? await Task.sleep(for: .milliseconds(550))
                    count = min(count + 10, 50)
                }
            }, hasMore: count < 50)
        }
    }
}
