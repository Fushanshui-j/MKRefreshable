//
//  ScrollRefreshController.swift
//  Refreshable
//
//  Created by Fushanshui on 11/27/26.
//


import Foundation

// ScrollRefreshController: 命令入口：页面主动开始刷新
@MainActor
public final class ScrollRefreshController {
    public init() {}

    weak var coordinator: ScrollRefreshCoordinator?

    @discardableResult
    public func beginHeaderRefreshing() -> Bool {
        coordinator?.beginHeaderRefreshing() ?? false
    }
}
