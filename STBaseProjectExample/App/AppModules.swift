//
//  AppModules.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import Foundation
import STBaseProject

/// 演示：通过 `STContainer` 注册/解析的运行时信息。
/// 环境名是宿主元数据，配置快照来自宿主在启动时注入的值。
struct AppRuntimeInfo: Sendable {
    let environmentName: String
    let configuration: STAppConfiguration
}

// MARK: - 启动模块

/// 日志模块：`priority = -100`，最早启动，保证后续模块的日志都能被正确格式化与输出。
///
/// `STBootstrap` 分两阶段执行模块：
/// 1. `registerServices(in:)`：同步向容器注册依赖；
/// 2. `start(context:container:)`：按 `priority` 升序异步启动，可读取 `context.configuration`。
struct AppLoggingModule: STModule {

    let identifier = "app.logging"
    let priority = -100
    let environmentName: String

    func start(context: STBootstrapContext, container: STContainer) async throws {
        let configuration = context.configuration

        STLogManager.bootstrap(.init(
            minimumLevel: STLogLevel(configuration.minimumLogLevel),
            persistDefaultLogs: false,
            maxFileSize: 2 * 1024 * 1024,
            maxArchivedFiles: 5,
            retainedLogCountForDisplay: 1500,
            cloudTransport: nil,
            cloudBatchSize: 20
        ))

        var httpLog = STHTTPLogConfig.default
        httpLog.redactedHeaders = ["Authorization"]
        STHTTPSession.shared.logging = configuration.httpLogEnabled ? httpLog : .off

        STLog("日志模块已启动", level: .info, metadata: [
            "environment": self.environmentName,
            "minimumLogLevel": configuration.minimumLogLevel.rawValue,
            "httpLogEnabled": String(configuration.httpLogEnabled)
        ])
    }
}

/// 服务模块：只负责向容器注册依赖，启动阶段无异步操作。
///
/// 业务页面通过 `try STContainer.shared.resolve(STHTTPSession.self)` 或
/// `try STContainer.shared.resolve(AppRuntimeInfo.self)` 获取实例。
struct AppServicesModule: STModule {

    let identifier = "app.services"
    let priority = 0
    let environmentName: String
    let configuration: STAppConfiguration

    func registerServices(in container: STContainer) {
        container.register(STHTTPSession.self) { _ in
            STHTTPSession.shared
        }
        container.register(AppRuntimeInfo.self) { _ in
            AppRuntimeInfo(
                environmentName: self.environmentName,
                configuration: self.configuration
            )
        }
    }
}

/// 路由模块：`priority = 100`，最后启动，确保前序模块已就绪后再挂载路由表。
struct AppRouteModule: STModule {

    let identifier = "app.routes"
    let priority = 100

    func start(context: STBootstrapContext, container: STContainer) async throws {
        await MainActor.run {
            AppRoutes.registerAll()
        }
    }
}

// MARK: - 路由表

/// 骨架示例页统一在这里注册为路由，演示 `STRouter` 的三种用法：
/// - 字面量路径：`/skeleton/config`
/// - 参数段：`/skeleton/router/detail/:name`
/// - 模态展示：`transition: .present`
@MainActor
enum AppRoutes {

    static func registerAll() {
        let router = STRouter.shared
        router.unhandledHandler = { context in
            STLog("未匹配到路由：\(context.raw)", level: .warning)
        }

        do {
            try router.register("/skeleton/config") { _ in
                STAppConfigDemoViewController()
            }
            try router.register("/skeleton/network") { _ in
                STNetworkDemoViewController()
            }
            try router.register("/skeleton/router") { _ in
                STRouterDemoViewController()
            }
            try router.register("/skeleton/router/detail/:name") { context in
                STRouterDetailViewController(context: context)
            }
            try router.register("/skeleton/router/modal", transition: .present) { context in
                STRouterDetailViewController(context: context)
            }
            try router.register("/skeleton/security") { _ in
                STSecurityDemoViewController()
            }
            try router.register("/skeleton/localization") { _ in
                STLocalizationDemoViewController()
            }
            STLog("路由模块已启动，已注册 \(router.canOpen("/skeleton/config") ? "骨架示例路由" : "空路由表")", level: .debug)
        } catch {
            STLog("路由注册失败：\(error.localizedDescription)", level: .error)
        }
    }
}

private extension STLogLevel {

    init(_ level: STAppLogLevel) {
        switch level {
        case .debug: self = .debug
        case .info: self = .info
        case .warning: self = .warning
        case .error: self = .error
        case .fatal: self = .fatal
        }
    }
}
