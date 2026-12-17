//
//  MKScrollRefreshStyle.swift
//  MKRefreshable
//
//  Created by Fushanshui on 11/26/26.
//


import UIKit
import MJRefresh

@MainActor
public enum MKScrollRefreshStyle {

    /// 创建普通下拉刷新头部。
    public static func makeNormalHeader() -> MJRefreshHeader {
        let header = MJRefreshNormalHeader()

        header.setTitle("下拉刷新", for: .idle)
        header.setTitle("松手刷新", for: .pulling)
        header.setTitle("正在刷新...", for: .refreshing)

        return header
    }

    /// 创建自动加载更多的尾部。
    public static func makeAutoNormalFooter() -> MJRefreshFooter {
        let footer = MJRefreshAutoNormalFooter()

        footer.setTitle("上拉加载", for: .idle)
        footer.setTitle("正在加载...", for: .refreshing)
        footer.setTitle("没有更多数据啦～", for: .noMoreData)

        footer.stateLabel?.numberOfLines = 0

        return footer
    }
}
