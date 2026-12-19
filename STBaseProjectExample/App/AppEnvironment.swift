//
//  AppEnvironment.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import Foundation
import STBaseProject

/// 演示：宿主直接组装 `STAppConfiguration` 快照并在启动时注入骨架。
/// 骨架不感知环境，也不读取宿主配置来源；实际项目可从 xcconfig、Info.plist、远程配置或 Keychain 组装。
nonisolated enum AppEnvironment {

    /// 宿主元数据：仅用于日志与页面展示，不参与骨架配置决策。
    static let environmentName = "Demo"

    /// 示例中使用的命名 key；业务代码直接使用对应字符串的 `STEndpointKey` / `STCredentialKey`。
    static let endpointKey: STEndpointKey = .main
    static let credentialKey: STCredentialKey = "main"
    static let userEndpointKey: STEndpointKey = "user"
    static let userCredentialKey: STCredentialKey = "user"

    /// 演示用配置快照；宿主决定具体值，骨架拿到什么就使用什么。
    static let configuration = STAppConfiguration(
        endpoints: [
            .main: URL(string: "https://dev-api.example.com")!,
            "user": URL(string: "https://dev-user.example.com")!
        ],
        credentials: [
            "main": "dev-placeholder-key",
            "user": "dev-user-placeholder-key"
        ],
        minimumLogLevel: .debug,
        httpLogEnabled: true
    )
}
