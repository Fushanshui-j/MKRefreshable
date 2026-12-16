# MKRefreshable

为 UIKit 和 SwiftUI 提供 MJRefresh 刷新与分页接口。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

克隆仓库后，在 Xcode 打开 [MKRefreshableExample.xcodeproj](Example/MKRefreshableExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。示例直接引用本地 Package，可在 [示例源码](Example/MKRefreshableExample.swift) 中查看完整实现。

使用顶部分段切换 UIKit 和 SwiftUI。两套列表从 16 条开始，每次追加 10 条，到 36 条停止。下拉或点击主动刷新可以重新开始。下图分别为 UIKit 加载到底和 SwiftUI 刷新后的状态。

<img src="Docs/MKRefreshable1.jpg" width="275" alt="MKRefreshable 示例">
<img src="Docs/MKRefreshable2.jpg" width="275" alt="MKRefreshable 另一种显示状态">

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKRefreshable.git`，选择分支 `main`，将 `MKRefreshable` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKRefreshable.git", branch: "main")

// target.dependencies
.product(name: "MKRefreshable", package: "MKRefreshable")
```

### CocoaPods

```ruby
pod 'MKRefreshable', :git => 'https://github.com/Fushanshui-j/MKRefreshable.git', :branch => 'main'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## UIKit

让控制器遵守 `MKScrollRefreshable`，在 `viewDidLoad()` 中安装控件。默认页脚隐藏，列表有数据时传 `isVisible: true`。

```swift
import UIKit
import MKRefreshable

final class MKListController: UITableViewController, MKScrollRefreshable {
    private var count = 16

    override func viewDidLoad() {
        super.viewDidLoad()
        addHeaderRefresh(in: tableView)
        addFooterRefresh(in: tableView, isVisible: true)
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

上面只展示刷新接口，表格数据源与异步加载见完整示例。请求结束后再调用结束方法，失败时也要结束动画。主动触发使用 `beginHeaderRefreshing(tableView)`、`beginFooterRefreshing(tableView)`。单向刷新只安装需要的一端。自定义控件通过 `makeHeader`、`makeFooter` 闭包创建。

## SwiftUI

```swift
import SwiftUI
import MKRefreshable

struct MKFeedView: View {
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

- 在请求完成并更新数据后调用一次 `finish()`。示例用 `defer` 统一结束，切换上方分段会重新创建页面。
- 省略 `header` 或 `footer` 可以单独使用一端。`isVisible` 控制是否显示，`hasMore` 表示是否还有下一页。
- 主动刷新需等待滚动视图完成绑定。控制器返回 `false` 表示本次没有启动刷新。
- 自定义样式时创建 `MKScrollRefreshConfiguration.MKHeader` 或 `MKFooter`，传入稳定的 `styleID`、`makeView` 和 `action`。更换控件类型时同步更换标识。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)

## 在 Xcode 27 中编译 CocoaPods 依赖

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
