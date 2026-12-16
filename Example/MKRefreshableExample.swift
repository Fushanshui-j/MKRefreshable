//  Created by Fushanshui

import UIKit
import MKRefreshable

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        let navigation = UINavigationController(rootViewController: MKDemoController())
        navigation.view.tintColor = .systemIndigo
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        self.window = window
    }
}

import SwiftUI
import MJRefresh

/// 一个 UIKit 入口，两个页面各自维护独立的分页状态。
final class MKDemoController: UIViewController {
    private let tabs = UISegmentedControl(items: ["UIKit", "SwiftUI"])
    private var page: UIViewController?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MKRefreshable"
        view.backgroundColor = .systemGroupedBackground
        tabs.selectedSegmentIndex = 0
        tabs.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabs)
        NSLayoutConstraint.activate([
            tabs.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            tabs.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 18),
            tabs.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -18)
        ])
        tabs.addTarget(self, action: #selector(changePage), for: .valueChanged)
        changePage()
    }

    @objc private func changePage() {
        page?.willMove(toParent: nil)
        page?.view.removeFromSuperview()
        page?.removeFromParent()
        let next: UIViewController = tabs.selectedSegmentIndex == 0
            ? MKUIKitList() : UIHostingController(rootView: MKSwiftList())
        page = next
        addChild(next)
        let content = next.view!
        content.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: tabs.bottomAnchor, constant: 14),
            content.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            content.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        next.didMove(toParent: self)
    }
}

private enum MKFeed {
    static let size = 16
    static let limit = 36
    static let topics = ["城市漫步", "海岸日记", "手作器物", "山野旅行", "光影练习", "植物图鉴"]
    static let icons = ["building.2.fill", "water.waves", "cup.and.saucer.fill", "mountain.2.fill", "camera.fill", "leaf.fill"]
    static let colors: [UIColor] = [.systemIndigo, .systemBlue, .systemOrange, .systemTeal, .systemPink, .systemGreen]

    static func name(_ index: Int) -> String {
        topics[index % topics.count] + String(format: "  ·  %02d", index + 1)
    }

    static func next(_ current: Int) -> Int { min(current + 10, limit) }
}

final class MKUIKitList: UIViewController, UITableViewDataSource, MKScrollRefreshable {
    private let table = UITableView(frame: .zero, style: .plain)
    private let status = UILabel()
    private var count = MKFeed.size
    private var busy = false

    override func viewDidLoad() {
        super.viewDidLoad()
        let reload = UIButton(type: .system)
        reload.setTitle("主动刷新", for: .normal)
        reload.addAction(UIAction { [weak self] _ in
            guard let self, !busy else { return }
            beginHeaderRefreshing(table)
        }, for: .touchUpInside)
        let bar = UIStackView(arrangedSubviews: [status, reload])
        bar.isLayoutMarginsRelativeArrangement = true
        bar.directionalLayoutMargins = .init(top: 0, leading: 20, bottom: 0, trailing: 20)
        status.font = .preferredFont(forTextStyle: .subheadline)
        status.textColor = .secondaryLabel
        let stack = UIStackView(arrangedSubviews: [bar, table])
        stack.axis = .vertical
        stack.spacing = 10
        stack.frame = view.bounds
        stack.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(stack)
        table.rowHeight = 62
        table.dataSource = self
        table.allowsSelection = false
        table.register(UITableViewCell.self, forCellReuseIdentifier: "row")
        table.contentInsetAdjustmentBehavior = .never
        addHeaderRefresh(in: table)
        addFooterRefresh(in: table, isVisible: true)
        showCount()
    }

    private func showCount() { status.text = "UIKit  ·  \(count) / \(MKFeed.limit) 条" }

    func loadData() { request(first: true) }
    func loadMoreData() { request(first: false) }

    private func request(first: Bool) {
        guard !busy else {
            if first { table.mj_header?.endRefreshing() }
            else { table.mj_footer?.endRefreshing() }
            return
        }
        busy = true
        status.text = first ? "UIKit  ·  正在刷新" : "UIKit  ·  加载下一页"
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.5))
            count = first ? MKFeed.size : MKFeed.next(count)
            table.reloadData()
            if first { endHeaderRefreshing(table) }
            endFooterRefreshing(table, hasMore: count < MKFeed.limit)
            showCount()
            busy = false
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "row", for: indexPath)
        let i = indexPath.row
        let k = i % MKFeed.icons.count
        var item = cell.defaultContentConfiguration()
        item.text = MKFeed.name(i)
        item.image = UIImage(systemName: MKFeed.icons[k])
        item.imageProperties.tintColor = MKFeed.colors[k]
        cell.contentConfiguration = item
        return cell
    }
}

struct MKSwiftList: View {
    @State private var count = MKFeed.size
    @State private var controller = MKScrollRefreshController()
    @State private var message: String?

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(message ?? "SwiftUI  ·  \(count) / \(MKFeed.limit) 条")
                    .font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Button("主动刷新") { controller.beginHeaderRefreshing() }
                    .disabled(message != nil)
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 34)

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(0..<count, id: \.self) { i in
                        let k = i % MKFeed.icons.count
                        HStack(spacing: 14) {
                            Image(systemName: MKFeed.icons[k])
                                .foregroundStyle(Color(uiColor: MKFeed.colors[k]))
                                .frame(width: 28)
                            Text(MKFeed.name(i))
                            Spacer()
                        }
                        .padding(.horizontal, 18)
                        .frame(height: 62)
                        Divider().padding(.leading, 60)
                    }
                }
            }
            .background(Color(uiColor: .systemBackground))
            .scrollRefresh(
                controller: controller,
                header: .normal { finish in request(first: true, finish: finish) },
                footer: .autoNormal { finish in request(first: false, finish: finish) },
                hasMore: count < MKFeed.limit
            )
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func request(first: Bool, finish: @escaping () -> Void) {
        message = first ? "SwiftUI  ·  正在刷新" : "SwiftUI  ·  加载下一页"
        Task { @MainActor in
            defer { message = nil; finish() }
            try? await Task.sleep(for: .seconds(1.5))
            count = first ? MKFeed.size : MKFeed.next(count)
        }
    }
}
