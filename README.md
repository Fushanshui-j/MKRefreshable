# MKRefreshable

为 UIKit 和 SwiftUI 提供 MJRefresh 刷新与分页接口。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

用 Xcode 打开 [示例工程](Example/MKRefreshableExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。工程通过相对路径引用本地包。[查看完整示例](Example/MKRefreshableExample.swift)。

在视图中声明 @State private var count = 20。下拉恢复 20 条，上拉每次追加 10 条，达到 50 条停止加载。每次操作完成后调用一次 finish，包括失败路径。可省略 header 或 footer，或传入 isVisible 控制显示。UIKit 控制器可遵守 MKScrollRefreshable，调用 addHeaderRefresh(in:) 并实现 loadData()。

## Swift Package Manager

本地开发时在 Xcode 中选择 File → Add Package Dependencies → Add Local，选择本仓库根目录并勾选 `MKRefreshable`。使用远程版本时，添加以下依赖，并在目标的 dependencies 中添加 `.product(name: "MKRefreshable", package: "MKRefreshable")`。

```swift
.package(url: "https://github.com/Fushanshui-j/MKRefreshable.git", from: "1.0.0")
```

## CocoaPods

在 Podfile 的应用 target 内添加以下一行，按实际目录调整路径，再运行 `pod install` 并打开生成的 workspace。

```ruby
pod 'MKRefreshable', :path => '../MKRefreshable'
# 使用远程版本时，可将上面一行替换成下面一行
# pod 'MKRefreshable', :git => 'https://github.com/Fushanshui-j/MKRefreshable.git', :tag => '1.0.0'
```

依赖情况：MJRefresh 3.7.9。SwiftPM 使用 SwiftUIIntrospect 27.1，CocoaPods 使用 26.0。

## 使用片段

```swift
import MKRefreshable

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
```

## 作者

[Fushanshui](https://github.com/Fushanshui-j)

## 许可

见 [LICENSE](LICENSE)。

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
