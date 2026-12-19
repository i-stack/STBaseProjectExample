//
//  STAppConfigDemoViewController.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import UIKit
import STBaseProject

/// 演示：`STAppConfiguration` 注入、`STBootstrap` 模块启动与 `STContainer` 依赖解析。
final class STAppConfigDemoViewController: SkeletonDemoViewController {

    override var demoTitle: String { "启动与配置" }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.addDescription("""
        启动时 AppDelegate 在宿主侧组装 STAppConfiguration，通过 STBootstrapContext 注入骨架：
        - 骨架不感知环境，只使用注入的配置快照
        - 宿主直接决定端点、凭证与日志策略（示例为代码内演示配置）
        - 配置页会列出注入快照中的全部命名端点与凭证（当前示例含 main、user）
        - AppLoggingModule(-100)：读取 context.configuration 配置日志级别与 HTTP 日志开关
        - AppServicesModule(0)：向 STContainer 注册 STHTTPSession 与 AppRuntimeInfo
        - AppRouteModule(100)：向 STRouter 注册骨架示例路由
        """)

        self.addSection(title: "STAppConfiguration", actions: [
            ("打印当前配置快照", #selector(logConfiguration)),
            ("读取命名凭证（Demo）", #selector(logCredential))
        ])
        self.addSection(title: "STContainer / STBootstrap", actions: [
            ("从容器解析 AppRuntimeInfo", #selector(resolveRuntimeInfo)),
            ("查看 bootstrap 状态与已注册模块", #selector(logBootstrap))
        ])
        self.addLogView()
    }

    private var runtimeInfo: AppRuntimeInfo? {
        try? STContainer.shared.resolve(AppRuntimeInfo.self)
    }

    private var configuration: STAppConfiguration {
        self.runtimeInfo?.configuration ?? .fallback
    }

    @objc private func logConfiguration() {
        if let runtimeInfo = self.runtimeInfo {
            self.appendLog("host environment: \(runtimeInfo.environmentName)")
        } else {
            self.appendLog("host environment: <AppRuntimeInfo 未注册>")
        }
        let configuration = self.configuration
        let endpoints = configuration.endpoints.sorted { $0.key.rawValue < $1.key.rawValue }
        if endpoints.isEmpty {
            self.appendLog("endpoints: <未配置>")
        } else {
            for (key, url) in endpoints {
                self.appendLog("endpoint[\(key.rawValue)]: \(url.absoluteString)")
            }
        }
        self.appendLog("minimumLogLevel: \(configuration.minimumLogLevel.rawValue)")
        self.appendLog("httpLogEnabled: \(configuration.httpLogEnabled)")
    }

    @objc private func logCredential() {
        // 演示：只展示前 4 位，真实项目不要把敏感凭证打印到日志
        let configuration = self.configuration
        let keys = [AppEnvironment.credentialKey, AppEnvironment.userCredentialKey]
        for key in keys {
            if let value = configuration.credentials[key], !value.isEmpty {
                self.appendLog("credential[\(key.rawValue)]: \(value.prefix(4))…")
            } else {
                self.appendLog("credential[\(key.rawValue)]: <未配置>")
            }
            do {
                let value = try configuration.credential(key)
                self.appendLog("configuration.credential(\(key.rawValue)) 读取成功，长度 \(value.count)")
            } catch {
                self.appendLog("configuration.credential(\(key.rawValue)) 失败：\(error.localizedDescription)")
            }
        }
    }

    @objc private func resolveRuntimeInfo() {
        do {
            let info = try STContainer.shared.resolve(AppRuntimeInfo.self)
            self.appendLog("STContainer 解析 AppRuntimeInfo 成功，hostEnvironment=\(info.environmentName)")
        } catch {
            self.appendLog("STContainer 解析失败：\(error.localizedDescription)")
        }
    }

    @objc private func logBootstrap() {
        guard let appDelegate = UIApplication.shared.delegate as? STAppDelegate else {
            self.appendLog("当前 AppDelegate 未继承 STAppDelegate")
            return
        }
        self.appendLog("bootstrap.state: \(appDelegate.bootstrap.state)")
        self.appendLog("registered modules: \(appDelegate.bootstrap.registeredIdentifiers)")
        if let error = appDelegate.bootstrapError {
            self.appendLog("bootstrapError: \(error.localizedDescription)")
        }
    }
}
