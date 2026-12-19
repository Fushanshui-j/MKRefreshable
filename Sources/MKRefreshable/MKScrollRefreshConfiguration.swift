//
//  MKScrollRefreshConfiguration.swift
//  MKRefreshable
//
//  Created by Fushanshui on 11/26/26.
//


import UIKit
import MJRefresh

// MKScrollRefreshConfiguration: 需要什么控件、什么时候显示、执行什么加载方法
@MainActor
public struct MKScrollRefreshConfiguration {

    /// 可从任意队列通知加载结束。协调器会回到主队列更新刷新控件。
    public typealias Completion = @Sendable () -> Void

    /// 执行业务加载，并在结束时调用 completion。
    public typealias Action = @MainActor (@escaping Completion) -> Void

    @MainActor
    public struct Header {
        public init(styleID: String, isVisible: Bool = true,
                    makeView: @escaping @MainActor () -> MJRefreshHeader,
                    action: @escaping Action) {
            self.styleID = styleID
            self.isVisible = isVisible
            self.makeView = makeView
            self.action = action
        }

        let styleID: String
        public var isVisible: Bool
        let makeView: @MainActor () -> MJRefreshHeader
        let action: Action

        public static func normal(
            isVisible: Bool = true,
            action: @escaping Action
        ) -> Self {
            Self(
                styleID: "normal",
                isVisible: isVisible,
                makeView: {
                    MKScrollRefreshStyle.makeNormalHeader()
                },
                action: action
            )
        }
    }

    @MainActor
    public struct Footer {
        public init(styleID: String, isVisible: Bool = true,
                    makeView: @escaping @MainActor () -> MJRefreshFooter,
                    action: @escaping Action) {
            self.styleID = styleID
            self.isVisible = isVisible
            self.makeView = makeView
            self.action = action
        }

        let styleID: String
        public var isVisible: Bool
        let makeView: @MainActor () -> MJRefreshFooter
        let action: Action

        public static func autoNormal(
            isVisible: Bool = true,
            action: @escaping Action
        ) -> Self {
            Self(
                styleID: "autoNormal",
                isVisible: isVisible,
                makeView: {
                    MKScrollRefreshStyle.makeAutoNormalFooter()
                },
                action: action
            )
        }
    }

    public init(header: Header? = nil, footer: Footer? = nil, hasMore: Bool = true) {
        self.header = header
        self.footer = footer
        self.hasMore = hasMore
    }

    public var header: Header? = nil
    public var footer: Footer? = nil
    public var hasMore: Bool = true
}
