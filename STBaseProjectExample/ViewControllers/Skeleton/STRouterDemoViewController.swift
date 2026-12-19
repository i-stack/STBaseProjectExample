//
//  STRouterDemoViewController.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import UIKit
import STBaseProject

/// 演示：`STRouter` 的注册与多种打开方式。
///
/// 路由表在 `AppRouteModule` 启动时注册（见 `AppRoutes.registerAll()`）：
/// - 菜单与示例页均通过 `STRouter.shared.open("/skeleton/...")` 打开；
/// - 支持字面量、`:参数` 与末段 `*` 通配符，也支持 URL 形式。
final class STRouterDemoViewController: SkeletonDemoViewController {

    override var demoTitle: String { "路由（STRouter）" }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.addDescription("""
        路由模式在 AppRouteModule 中统一注册；open 会按注册顺序取第一个匹配项：
        - push：/skeleton/router/detail/:name
        - present：/skeleton/router/modal
        - URL：stexample://skeleton/router/detail/deeplink
        """)

        self.addSection(title: "打开路由", actions: [
            ("push：/skeleton/router/detail/示例?from=router", #selector(openPushRoute)),
            ("present：/skeleton/router/modal", #selector(openPresentRoute)),
            ("URL：stexample://skeleton/router/detail/deeplink?from=url", #selector(openURLRoute)),
            ("未注册路由（触发 unhandledHandler）", #selector(openUnhandledRoute)),
            ("判断路由是否存在 canOpen", #selector(checkCanOpen))
        ])
        self.addLogView(height: 180)
    }

    @objc private func openPushRoute() {
        let opened = STRouter.shared.open("/skeleton/router/detail/示例?from=router")
        self.appendLog("open push -> \(opened)")
    }

    @objc private func openPresentRoute() {
        let opened = STRouter.shared.open("/skeleton/router/modal")
        self.appendLog("open present -> \(opened)")
    }

    @objc private func openURLRoute() {
        guard let url = URL(string: "stexample://skeleton/router/detail/deeplink?from=url") else { return }
        let opened = STRouter.shared.open(url)
        self.appendLog("open url -> \(opened)")
    }

    @objc private func openUnhandledRoute() {
        let opened = STRouter.shared.open("/skeleton/not-found")
        self.appendLog("open unhandled -> \(opened)")
    }

    @objc private func checkCanOpen() {
        let router = STRouter.shared
        self.appendLog("canOpen(/skeleton/config) = \(router.canOpen("/skeleton/config"))")
        self.appendLog("canOpen(/skeleton/not-found) = \(router.canOpen("/skeleton/not-found"))")
    }
}

/// 演示：路由目标页面通过 `STRouteContext` 读取路径参数与查询参数。
///
/// 既作为 push 目标，也作为 `.present` 路由目标；返回按钮由 `BaseViewController` 自动处理 pop / dismiss。
final class STRouterDetailViewController: SkeletonDemoViewController {

    private let context: STRouteContext

    init(context: STRouteContext) {
        self.context = context
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var demoTitle: String { "路由详情" }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.addDescription("本页由 STRouter 命中模式后创建，路由参数通过 STRouteContext 注入。")
        self.addSection(title: "STRouteContext", actions: [
            ("重新打印上下文", #selector(logContext))
        ])
        self.addLogView(height: 160)
        self.logContext()
    }

    @objc private func logContext() {
        self.appendLog("raw: \(self.context.raw)")
        self.appendLog("path: \(self.context.path)")
        self.appendLog("parameters: \(self.context.parameters)")
    }
}
