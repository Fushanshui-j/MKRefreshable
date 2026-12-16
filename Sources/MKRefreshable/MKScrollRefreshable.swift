//
//  MKScrollRefreshable.swift
//  MKRefreshable
//
//  Created by Fushanshui on 11/26/26.
//

import UIKit
import MJRefresh

@MainActor
@objc public protocol MKScrollRefreshable: AnyObject {
    /// 下拉刷新。
    @objc optional func loadData()

    /// 加载更多。
    @objc optional func loadMoreData()
}

@MainActor
public extension MKScrollRefreshable {

    func addHeaderRefresh(
        in scrollView: UIScrollView,
        isVisible: Bool = true,
        makeHeader: @MainActor () -> MJRefreshHeader = {
            MKScrollRefreshStyle.makeNormalHeader()
        }
    ) {
        let header = makeHeader()

        header.isHidden = !isVisible

        header.refreshingBlock = { [weak self, weak scrollView, weak header] in
            guard let self = self,
                  let scrollView = scrollView,
                  let header = header else {
                return
            }

            if scrollView.mj_header === header {
                self.loadData?()
            }
        }

        scrollView.mj_header = header
    }

    func addFooterRefresh(
        in scrollView: UIScrollView,
        isVisible: Bool = false,
        makeFooter: @MainActor () -> MJRefreshFooter = {
            MKScrollRefreshStyle.makeAutoNormalFooter()
        }
    ) {
        let footer = makeFooter()

        footer.isHidden = !isVisible

        footer.refreshingBlock = { [weak self, weak scrollView, weak footer] in
            guard let self = self,
                  let scrollView = scrollView,
                  let footer = footer else {
                return
            }

            if scrollView.mj_footer === footer {
                self.loadMoreData?()
            }
        }

        scrollView.mj_footer = footer
    }

    /// 开始下拉刷新。
    func beginHeaderRefreshing(_ scrollView: UIScrollView) {
        guard let header = scrollView.mj_header,
              !header.isHidden else {
            return
        }

        header.beginRefreshing()
    }

    /// 开始加载更多。
    func beginFooterRefreshing(_ scrollView: UIScrollView) {
        guard let footer = scrollView.mj_footer,
              !footer.isHidden,
              footer.state != .noMoreData else {
            return
        }

        footer.beginRefreshing()
    }

    /// 结束下拉刷新。
    func endHeaderRefreshing(_ scrollView: UIScrollView) {
        scrollView.mj_header?.endRefreshing()
        // 只要头部刷新结束,必须重置尾部刷新没有更多数据的状态
        scrollView.mj_footer?.resetNoMoreData()
    }

    /// 结束加载更多，并设置分页状态。
    func endFooterRefreshing(
        _ scrollView: UIScrollView,
        hasMore: Bool
    ) {
        guard let footer = scrollView.mj_footer else {
            return
        }

        if hasMore {
            footer.endRefreshing()
        } else {
            footer.endRefreshingWithNoMoreData()
        }
    }
}
