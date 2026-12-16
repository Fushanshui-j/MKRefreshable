//
//  MKScrollRefreshCoordinator.swift
//  MKRefreshable
//
//  Created by Fushanshui on 11/26/26.
//

import UIKit
import MJRefresh
import Combine

// MKScrollRefreshCoordinator：安装控件，管理一次刷新的开始与结束
@MainActor
public final class MKScrollRefreshCoordinator: NSObject, ObservableObject, MKScrollRefreshable {

    private enum MKRefreshKind: Equatable {
        case header
        case footer
    }

    private struct MKCurrentRefresh {
        let id = UUID()
        let kind: MKRefreshKind
        var isEnding = false
    }

    @Published public private(set) var headerSpace: CGFloat = 0
    @Published public private(set) var footerSpace: CGFloat = 0

    private var configuration = MKScrollRefreshConfiguration()

    private var currentRefresh: MKCurrentRefresh?

    private var isProgrammaticHeaderRefresh = false

    private var lastSubmittedHasMore: Bool?

    private weak var scrollView: UIScrollView?

    private var headerStyleID: String?
    private var footerStyleID: String?

    // MARK: 设置要加上刷新控件的滚动视图
    public func attach(to scrollView: UIScrollView) -> Bool {
        guard self.scrollView !== scrollView else {
            return false
        }

        // 让旧操作的完成回调失效。
        currentRefresh = nil
        isProgrammaticHeaderRefresh = false

        // 新滚动视图不能沿用旧控件的占位。
        if headerSpace != 0 {
            headerSpace = 0
        }
        if footerSpace != 0 {
            footerSpace = 0
        }

        // 新滚动视图需要重新同步分页状态。
        lastSubmittedHasMore = nil

        self.scrollView?.mj_header = nil
        self.scrollView?.mj_footer = nil

        self.scrollView = scrollView

        headerStyleID = nil
        footerStyleID = nil

        return true
    }

    // MARK: 更新刷新控件
    public func update(_ configuration: MKScrollRefreshConfiguration) {
        self.configuration = configuration

        guard let scrollView else {
            return
        }

        updateHeader(in: scrollView)
        updateFooter(in: scrollView)
        updateFooterSpace(in: scrollView)
        updatePaginationState(in: scrollView)
    }

    private func updateHeader(in scrollView: UIScrollView) {
        guard currentRefresh?.kind != .header,
              scrollView.mj_header?.isRefreshing != true else {
            return
        }

        // 没有头部配置，移除头部控件。
        guard let headerConfiguration = configuration.header else {
            scrollView.mj_header = nil
            headerStyleID = nil
            return
        }

        // 控件不存在，或者样式改变，才重新创建。
        if scrollView.mj_header == nil || headerStyleID != headerConfiguration.styleID {

            addHeaderRefresh(
                in: scrollView,
                isVisible: headerConfiguration.isVisible,
                makeHeader: headerConfiguration.makeView
            )

            if let header = scrollView.mj_header {
                configureHeaderAnimation(header)
            }

            headerStyleID = headerConfiguration.styleID
        } else {
            // 样式没变，复用已有控件，只更新显隐。
            scrollView.mj_header?.isHidden = !headerConfiguration.isVisible
        }
    }

    private func configureHeaderAnimation(_ header: MJRefreshHeader) {
        header.isCollectionViewAnimationBug = true

        header.endRefreshingAnimationBeginAction = {
            [weak self, weak header] in

            guard let self,
                  let header,
                  let scrollView = self.scrollView,
                  scrollView.mj_header === header else {
                return
            }

            self.headerSpace = 0

            let targetY = -scrollView.adjustedContentInset.top

            if scrollView.contentOffset.y < targetY {
                scrollView.setContentOffset(
                    CGPoint(
                        x: scrollView.contentOffset.x,
                        y: targetY
                    ),
                    animated: false
                )
            }
        }
    }

    private func updateFooter(in scrollView: UIScrollView) {
        guard currentRefresh?.kind != .footer,
              scrollView.mj_footer?.isRefreshing != true else {
            return
        }

        // 没有尾部配置，移除尾部控件。
        guard let footerConfiguration = configuration.footer else {
            scrollView.mj_footer = nil
            footerStyleID = nil
            return
        }

        // 控件不存在，或者样式改变，才重新创建。
        if scrollView.mj_footer == nil || footerStyleID != footerConfiguration.styleID {

            addFooterRefresh(
                in: scrollView,
                isVisible: footerConfiguration.isVisible,
                makeFooter: footerConfiguration.makeView
            )

            footerStyleID = footerConfiguration.styleID
        } else {
            // 样式没变，复用已有控件，只更新显隐。
            scrollView.mj_footer?.isHidden = !footerConfiguration.isVisible
        }
    }

    private func updateFooterSpace(in scrollView: UIScrollView) {
        let space: CGFloat
        if let footer = scrollView.mj_footer,
           !footer.isHidden {
            space = footer.bounds.height
        } else {
            space = 0
        }

        // @Published 在重复赋相同值时也会发送通知，避免触发视图反复更新。
        guard footerSpace != space else { return }
        footerSpace = space
    }

    private func updatePaginationState(in scrollView: UIScrollView) {
        guard currentRefresh == nil,
              let footer = scrollView.mj_footer,
              !footer.isRefreshing else {
            return
        }

        let targetChanged =
        lastSubmittedHasMore != configuration.hasMore

        let stateNeedsUpdate = configuration.hasMore
        ? footer.state == .noMoreData
        : footer.state != .noMoreData

        guard targetChanged || stateNeedsUpdate else {
            return
        }

        lastSubmittedHasMore = configuration.hasMore

        endFooterRefreshing(
            scrollView,
            hasMore: configuration.hasMore
        )
    }

    // MARK: 刷新控件调用刷新的方法
    @objc public func loadData() {
        let header = configuration.header

        let canLoad =
        header?.isVisible == true ||
        isProgrammaticHeaderRefresh

        let action = canLoad ? header?.action : nil

        startRefresh(.header, action: action)
    }

    @objc public func loadMoreData() {
        let footer = configuration.footer

        let canLoad =
        footer?.isVisible == true &&
        configuration.hasMore

        let action = canLoad ? footer?.action : nil

        startRefresh(.footer, action: action)
    }

    // MARK: 获取刷新控件
    private func refreshView(
        for kind: MKRefreshKind
    ) -> MJRefreshComponent? {
        switch kind {
        case .header:
            return scrollView?.mj_header
        case .footer:
            return scrollView?.mj_footer
        }
    }

    // MARK: 开始刷新
    private func startRefresh(
        _ kind: MKRefreshKind,
        action: MKScrollRefreshConfiguration.Action?
    ) {
        guard let component = refreshView(for: kind) else {
            return
        }

        if let refresh = currentRefresh {
            if refresh.kind != kind || refresh.isEnding {
                component.endRefreshing()
            }
            return
        }

        // 创建并保存“这一次刷新”。
        let refresh = MKCurrentRefresh(kind: kind)
        currentRefresh = refresh
        let id = refresh.id

        if kind == .header {
            headerSpace = component.bounds.height
        }

        let completion: MKScrollRefreshConfiguration.Completion = { [weak self] in
            DispatchQueue.main.async { [weak self] in
                self?.endRefresh(id: id)
            }
        }

        if let action, !component.isHidden {
            action(completion)
        } else {
            completion()
        }
    }

    // MARK: 结束刷新
    private func endRefresh(id: UUID) {
        guard var refresh = currentRefresh,
              refresh.id == id,
              !refresh.isEnding else {
            return
        }

        refresh.isEnding = true
        currentRefresh = refresh

        guard let scrollView = self.scrollView,
              let component = refreshView(for: refresh.kind),
              component.isRefreshing else {
            finishRefresh(id: id)
            return
        }

        component.endRefreshingCompletionBlock = {
            [weak self, weak component] in

            component?.endRefreshingCompletionBlock = nil

            // 等 MJRefresh 内部的状态切换返回后，再更新配置。
            DispatchQueue.main.async { [weak self] in
                self?.finishRefresh(id: id)
            }
        }

        // 头部刷新才需要执行的处理。
        if refresh.kind == .header {
            (component as? MJRefreshHeader)?
                .isCollectionViewAnimationBug = false

            endHeaderRefreshing(scrollView)
        }

        // 两种刷新都需要根据本次结果更新尾部状态。
        endFooterRefreshing(
            scrollView,
            hasMore: configuration.hasMore
        )
    }

    private func finishRefresh(id: UUID) {
        guard currentRefresh?.id == id else {
            return
        }

        // 本次刷新已彻底结束，恢复空闲。
        currentRefresh = nil
        isProgrammaticHeaderRefresh = false

        headerSpace = 0

        scrollView?.mj_header?.isCollectionViewAnimationBug = true

        update(configuration)
    }

    // MARK: 触发头部刷新
    @discardableResult
    public func beginHeaderRefreshing() -> Bool {
        guard currentRefresh == nil,
              let scrollView = self.scrollView,
              configuration.header != nil,
              let header = scrollView.mj_header,
              !header.isRefreshing,
              scrollView.mj_footer?.isRefreshing != true else {
            return false
        }

        isProgrammaticHeaderRefresh = true

        // 空状态时，刷新头可能原本被隐藏。
        header.isHidden = false

        // 调用 MKScrollRefreshable 中已有的方法。
        beginHeaderRefreshing(scrollView)

        return true
    }
}
