//
//  MKScrollRefreshModifier.swift
//  MKRefreshable
//
//  Created by Fushanshui on 11/26/26.
//


import SwiftUI
import UIKit
import MJRefresh
#if SWIFT_PACKAGE
import SwiftUIIntrospect
#else
@_spi(Advanced) import SwiftUIIntrospect
#endif

// MKScrollRefreshModifier：保存 Coordinator、取得 UIScrollView、传入最新配置
@MainActor
struct MKScrollRefreshModifier: ViewModifier {
    let configuration: MKScrollRefreshConfiguration

    let controller: MKScrollRefreshController?

    @StateObject private var coordinator = MKScrollRefreshCoordinator()

    func body(content: Content) -> some View {
        refreshContent(content)
            .introspect(
                .scrollView,
                on: .iOS(.v16...)
            ) { scrollView in
                DispatchQueue.main.async { [weak scrollView] in
                    guard let scrollView else { return }

                    _ = coordinator.attach(to: scrollView)
                    coordinator.update(configuration)
                    controller?.coordinator = coordinator
                }
            }
    }

    @ViewBuilder
    private func refreshContent(_ content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content
                .contentMargins(
                    .top,
                    coordinator.headerSpace,
                    for: .scrollContent
                )
                .contentMargins(
                    .bottom,
                    coordinator.footerSpace,
                    for: .scrollContent
                )
        } else {
            // iOS 16 用透明安全区占位预留刷新空间，滚动视图仍可延伸到栏的背后。
            content
                .safeAreaInset(edge: .top, spacing: 0) {
                    Color.clear
                        .frame(height: coordinator.headerSpace)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.clear
                        .frame(height: coordinator.footerSpace)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
        }
    }
}

extension View {
    /// 给滚动视图添加刷新控件
    /// - Parameters:
    ///   - controller: 控制主动刷新
    ///   - header: 头部刷新
    ///   - footer: 尾部刷新
    ///   - hasMore: 是否有更多数据
    /// - Returns: some View
    @MainActor
    public func scrollRefresh(
        controller: MKScrollRefreshController? = nil,
        header: MKScrollRefreshConfiguration.MKHeader? = nil,
        footer: MKScrollRefreshConfiguration.MKFooter? = nil,
        hasMore: Bool = true
    ) -> some View {
        modifier(
            MKScrollRefreshModifier(
                configuration: MKScrollRefreshConfiguration(
                    header: header,
                    footer: footer,
                    hasMore: hasMore
                ),
                controller: controller
            )
        )
    }
}
