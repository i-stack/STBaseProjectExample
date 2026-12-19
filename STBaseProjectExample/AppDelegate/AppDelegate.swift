//
//  AppDelegate.swift
//  STBaseProject
//
//  Created by 寒江孤影 on 05/16/2017.
//

import UIKit
import STBaseProject

/// 演示：继承 `STAppDelegate` 接入骨架启动链路。
///
/// 启动顺序：
/// 1. `init`：宿主组装 `STAppConfiguration` → 通过 `bootstrapContext` 注入骨架 → 注册 `STModule`；
/// 2. `didFinishLaunching`：完成 UI / 本地化等启动配置，再回调 `super` 触发 `bootstrap.start()`；
/// 3. `STBootstrap` 按 `priority` 升序启动模块（日志 → 服务 → 路由）。
@UIApplicationMain
final class AppDelegate: STAppDelegate {

    override init() {
        super.init()

        // 1) 宿主决定配置值，启动快照通过上下文注入骨架
        let configuration = AppEnvironment.configuration
        self.bootstrapContext = STBootstrapContext(configuration: configuration)

        // 2) 注册启动模块（重复标识会抛 STBootstrapError.duplicateModule）
        do {
            try self.bootstrap.register(
                AppLoggingModule(environmentName: AppEnvironment.environmentName)
            )
            try self.bootstrap.register(
                AppServicesModule(
                    environmentName: AppEnvironment.environmentName,
                    configuration: configuration
                )
            )
            try self.bootstrap.register(AppRouteModule())
        } catch {
            STLog("启动模块注册失败：\(error.localizedDescription)", level: .error)
        }

        // 3) 启动失败时的统一兜底（错误同时保存在 bootstrapError）
        self.bootstrapErrorHandler = { error in
            STLog("STBootstrap 启动失败：\(error.localizedDescription)", level: .error)
        }
    }

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // 设计基准尺寸与导航栏高度通过 STBaseConfig 统一配置
        STBaseConfig.shared.configureInterface(
            designSize: CGSize(width: 375, height: 812),
            navigationBarContentHeight: 50
        )
        STBaseConfig.shared.configureAppearance(mode: .system)

        // 完成本地化管理器初始化，并恢复上次选择的语言（无记录时跟随系统）
        Bundle.st_configureLocalization()

        self.configureHUD()

        // super 内部会分发 didFinishLaunching 观察者并触发 bootstrap.start()
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func configureHUD() {
        STHUD.sharedHUD.defaultIconPosition = .left
        var theme = STHUDTheme()
        theme.textColor = UIColor.white
        theme.detailTextColor = UIColor.white.withAlphaComponent(0.7)
        theme.labelFont = UIFont.st_preferredFont(ofSize: 16, forTextStyle: .headline, weight: .semibold)
        theme.detailLabelFont = UIFont.st_preferredFont(ofSize: 16, forTextStyle: .subheadline)
        STHUD.sharedHUD.applyTheme(theme)
    }
}
