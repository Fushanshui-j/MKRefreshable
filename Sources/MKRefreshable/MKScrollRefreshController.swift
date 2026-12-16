//
//  MKScrollRefreshController.swift
//  MKRefreshable
//
//  Created by Fushanshui on 11/27/26.
//


import Foundation

// MKScrollRefreshController: 命令入口：页面主动开始刷新
@MainActor
public final class MKScrollRefreshController {
    public init() {}

    weak var coordinator: MKScrollRefreshCoordinator?

    @discardableResult
    public func beginHeaderRefreshing() -> Bool {
        coordinator?.beginHeaderRefreshing() ?? false
    }
}
