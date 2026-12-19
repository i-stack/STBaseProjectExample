//
//  AppSceneObserver.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import UIKit
import STBaseProject

/// 演示：通过 `STSceneDelegate.observers` 接收场景生命周期与深链回调，
/// 无需重写 SceneDelegate 中的每个代理方法。
@MainActor
final class AppSceneObserver: STSceneLifecycleObserver {

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        STLog("Scene willConnectTo", level: .debug)
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        STLog("Scene didBecomeActive", level: .debug)
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        STLog("Scene didEnterBackground", level: .debug)
    }

    /// 深链统一交给 `STRouter`：
    /// `xcrun simctl openurl booted "stexample://skeleton/router/detail/deeplink?from=deeplink"`
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        URLContexts.forEach { context in
            let url = context.url
            STLog("收到深链：\(url.absoluteString)", level: .info)
            if !STRouter.shared.open(url) {
                STLog("深链未匹配到路由：\(url.absoluteString)", level: .warning)
            }
        }
    }
}
