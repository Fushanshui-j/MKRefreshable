Pod::Spec.new do |s|
  s.name = 'MKRefreshable'
  s.version = '1.0.0'
  s.summary = '为 UIKit 和 SwiftUI 提供 MJRefresh 刷新与分页接口。'
  s.homepage = 'https://github.com/Fushanshui-j/MKRefreshable'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKRefreshable.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKRefreshable/**/*.swift'
  s.dependency 'MJRefresh', '~> 3.7'
  s.dependency 'SwiftUIIntrospect', '~> 26.0'
end
