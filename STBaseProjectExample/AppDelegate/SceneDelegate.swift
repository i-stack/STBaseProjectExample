//
//  SceneDelegate.swift
//  STBaseProject
//
//  Created by 寒江孤影 on 05/16/2017.
//  Copyright (c) 2019 STBaseProject. All rights reserved.
//

import UIKit
import STBaseProject

/// 演示：继承 `STSceneDelegate`，只需覆盖 `makeRootViewController(for:)` 提供根控制器；
/// 窗口创建、生命周期分发与深链回调由基类统一处理。
final class SceneDelegate: STSceneDelegate {

    /// `STLifecycleDispatcher` 以弱引用保存观察者，宿主需要自行强引用。
    private let sceneObserver = AppSceneObserver()

    override init() {
        super.init()
        // 场景生命周期与深链观察者（见 AppSceneObserver）
        self.observers.add(self.sceneObserver)
    }

    override func makeRootViewController(for window: UIWindow) -> UIViewController? {
        let rootViewController = ViewController(nibName: "ViewController", bundle: nil)
        return UINavigationController(rootViewController: rootViewController)
    }
}
