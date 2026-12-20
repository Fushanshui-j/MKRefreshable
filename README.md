# MKRefreshable

为 UIKit 和 SwiftUI 提供 MJRefresh 刷新与分页接口。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

[集成](#集成) · [快速开始](#快速开始) · [公开接口](#公开接口) · [运行示例](#运行示例) · [常见问题](#常见问题)

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKRefreshable.git`，选择分支 `master`，将 `MKRefreshable` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKRefreshable.git", branch: "master")

// target.dependencies
.product(name: "MKRefreshable", package: "MKRefreshable")
```

### CocoaPods

```ruby
pod 'MKRefreshable', :git => 'https://github.com/Fushanshui-j/MKRefreshable.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## 快速开始

把下面这段放进页面里就能看到效果。完整交互见 [示例源码](Example/MKRefreshable/MKRefreshableExample.swift)。

```swift
import UIKit
import MKRefreshable

final class ListController: UITableViewController, MKScrollRefreshable {
    private var count = 16

    override func viewDidLoad() {
        super.viewDidLoad()
        addHeaderRefresh(in: tableView)
        addFooterRefresh(in: tableView, isVisible: true)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "row")
            ?? UITableViewCell(style: .default, reuseIdentifier: "row")
        cell.textLabel?.text = "第 \(indexPath.row + 1) 条"
        return cell
    }

    func loadData() {
        count = 16
        tableView.reloadData()
        endHeaderRefreshing(tableView)
        endFooterRefreshing(tableView, hasMore: count < 36)
    }

    func loadMoreData() {
        count = min(count + 10, 36)
        tableView.reloadData()
        endFooterRefreshing(tableView, hasMore: count < 36)
    }
}
```

## 公开接口

### 案例演练 · 同一组数据分别验证 UIKit 和 SwiftUI

先在 UIKit 分段完成以下操作，再切换 SwiftUI 重复一次。切换分段会重新创建页面，请分别观察各自的计数。

| 操作 | 预期条数 | 需要确认的行为 |
| --- | --- | --- |
| 打开列表 | 16 | 有数据，可继续加载 |
| 第一次滑到底部 | 26 | 前 16 条保留，新内容追加到末尾 |
| 再次滑到底部 | 36 | 页脚进入没有更多数据的状态 |
| 继续上拉 | 36 | 不再追加数据 |
| 回到顶部下拉，或点「主动刷新」 | 16 | 第一页替换旧数据，恢复分页 |
| 再次滑到底部 | 26 | 刷新后可以再次加载 |

### 接入真实接口时怎么处理

- 首次加载显示骨架时，先隐藏刷新控件。请求完成后按产品需求决定是否允许下拉，空列表通常隐藏页脚。
- 刷新成功替换数据，分页成功追加数据。根据接口返回的 `hasNext` 更新是否还有下一页，示例中的 36 仅用于模拟最后一页。
- 请求失败时保留已有数据和原分页位置，并结束当前动画。SwiftUI 的 `finish()` 放在异步请求完成路径上，每次调用一次。在发起请求后立即调用会让动画提前结束。
- 空状态按钮如果需要调用 `beginHeaderRefreshing()`，页面中必须仍有已绑定的滚动视图和可用的刷新头。空状态完全替换了列表时，按钮可直接调用第一页加载逻辑。

### UIKit

让控制器遵守 `MKScrollRefreshable`，在 `viewDidLoad()` 中安装控件。默认页脚隐藏，列表有数据时传 `isVisible: true`。

```swift
import UIKit
import MKRefreshable

final class ListController: UITableViewController, MKScrollRefreshable {
    private var count = 16

    override func viewDidLoad() {
        super.viewDidLoad()
        addHeaderRefresh(in: tableView)
        addFooterRefresh(in: tableView, isVisible: true)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "row")
            ?? UITableViewCell(style: .default, reuseIdentifier: "row")
        cell.textLabel?.text = "第 \(indexPath.row + 1) 条"
        return cell
    }

    func loadData() {
        count = 16
        tableView.reloadData()
        endHeaderRefreshing(tableView)
        endFooterRefreshing(tableView, hasMore: count < 36)
    }

    func loadMoreData() {
        count = min(count + 10, 36)
        tableView.reloadData()
        endFooterRefreshing(tableView, hasMore: count < 36)
    }
}
```

以上用同步修改条数演示数据源更新。异步加载见完整示例。请求结束后再调用结束方法，失败时也要结束动画。主动触发使用 `beginHeaderRefreshing(tableView)`、`beginFooterRefreshing(tableView)`。单向刷新只安装需要的一端。自定义控件通过 `makeHeader`、`makeFooter` 闭包创建。

### SwiftUI

```swift
import SwiftUI
import MKRefreshable

struct FeedView: View {
    @State private var count = 16
    @State private var controller = MKScrollRefreshController()

    var body: some View {
        VStack {
            Button("主动刷新") { controller.beginHeaderRefreshing() }
            ScrollView {
                LazyVStack {
                    ForEach(0..<count, id: \.self) { index in
                        Text("第 \(index + 1) 条").frame(height: 64)
                    }
                }
            }
            .scrollRefresh(
                controller: controller,
                header: .normal { finish in
                    count = 16
                    finish()
                },
                footer: .autoNormal(isVisible: count > 0) { finish in
                    count = min(count + 10, 36)
                    finish()
                },
                hasMore: count < 36
            )
        }
    }
}
```

- 在请求完成并更新数据后调用一次 `finish()`。完成闭包遵守 `@Sendable`，可以传入后台回调。协调器会回到主队列结束刷新，页面状态仍应在主执行器上更新。示例用 `defer` 统一结束，切换上方分段会重新创建页面。
- 省略 `header` 或 `footer` 可以单独使用一端。`isVisible` 控制是否显示，`hasMore` 表示是否还有下一页。
- 主动刷新需等待滚动视图完成绑定。控制器返回 `false` 表示本次没有启动刷新。
- 自定义样式时创建 `MKScrollRefreshConfiguration.Header` 或 `Footer`，传入稳定的 `styleID`、`makeView` 和 `action`。更换控件类型时同步更换标识。

## 运行示例

克隆仓库后，在 Xcode 打开 [MKRefreshableExample.xcodeproj](Example/MKRefreshableExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。示例工程已配置好组件依赖，可在 [示例源码](Example/MKRefreshable/MKRefreshable/MKRefreshableExample.swift) 中查看完整实现。

使用顶部分段切换 UIKit 和 SwiftUI。两套列表从 16 条开始，每次追加 10 条，到 36 条停止。下拉或点击主动刷新可以重新开始。下图分别为 UIKit 加载到底和 SwiftUI 刷新后的状态。

<img src="Docs/MKRefreshable1.jpg" width="275" alt="MKRefreshable 示例">
<img src="Docs/MKRefreshable2.jpg" width="275" alt="MKRefreshable 另一种显示状态">

CocoaPods 示例打开 `Example/MKRefreshable.xcworkspace`。Swift Package Manager 示例打开 `Example/MKRefreshableExample.xcodeproj`。

## 常见问题

### 在 Xcode 27 中编译 CocoaPods 依赖

如果第三方依赖的部署版本过低，在 Podfile 的现有 post_install 中合并以下逻辑，再执行 pod install。仅调整本组件依赖中低于 iOS 16 的目标。

```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    next unless target.name.match?(/^(MJRefresh|SwiftUIIntrospect)(-|$)/)
    target.build_configurations.each do |config|
      version = config.build_settings['IPHONEOS_DEPLOYMENT_TARGET']
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0' if version && version.to_f < 16
    end
  end
end
```


## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
