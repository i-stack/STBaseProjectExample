//
//  STNetworkDemoViewController.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import Combine
import UIKit
import STBaseProject

// MARK: - 接口模型与 STEndpoint

struct STDemoUser: Codable {
    let id: Int?
    let name: String?
    let role: String?
}

/// 演示：声明式接口定义。
/// - `serviceName` 对应宿主注入的 `STAppConfiguration` 中的命名端点（这里使用 `AppEnvironment.endpointKey`）；
/// - `mockResourceName` 指向 Bundle 内的 `demo_user.json`，命中时不会真正发网络请求。
struct STDemoUserEndpoint: STEndpoint {

    typealias Response = STDemoUser

    let id: Int
    var path: String { "/users/\(self.id)" }
    var serviceName: STEndpointKey { AppEnvironment.endpointKey }
    var mockResourceName: String? { "demo_user" }
}

/// 演示：真实请求端点（不提供 mockResourceName），示例域名会进入错误分支。
struct STDemoLiveEndpoint: STEndpoint {

    typealias Response = STDemoUser

    let id: Int
    var path: String { "/users/\(self.id)" }
    var serviceName: STEndpointKey { AppEnvironment.endpointKey }
    var timeoutInterval: TimeInterval? { 8 }
}

// MARK: - ViewModel

/// 演示：继承 `STBaseViewModel`，复用其 loadingState / errorPublisher / dataUpdated 状态机。
nonisolated final class STNetworkDemoViewModel: STBaseViewModel {

    /// 状态回调，页面据此输出 loadingState 变化。
    var onEvent: ((String) -> Void)?

    override func st_onLoading() {
        self.onEvent?("loadingState -> loading")
    }

    override func st_onLoaded() {
        self.onEvent?("loadingState -> loaded")
    }

    override func st_onFailed(_ error: STBaseError) {
        self.onEvent?("loadingState -> failed: \(error.errorDescription ?? "未知错误")")
        super.st_onFailed(error)
    }

    /// 演示：以 `STEndpoint` 发起请求时，重写 `st_dispatchRequestPublisher`，
    /// 把命名端点解析与 mock 能力接入基类的状态机。
    /// 若只需传绝对 URL，可直接使用 `st_getPublisher(url:responseType:)`。
    override func st_dispatchRequestPublisher(
        url: String,
        method: STHTTPMethod,
        parameters: [String: Any]?,
        encodingType: STParameterEncoder.EncodingType
    ) -> AnyPublisher<STHTTPResponse, Never> {
        guard let session = self.httpSession as? STHTTPSession else {
            return super.st_dispatchRequestPublisher(
                url: url,
                method: method,
                parameters: parameters,
                encodingType: encodingType
            )
        }
        let configuration = (try? STContainer.shared.resolve(AppRuntimeInfo.self))?.configuration ?? .fallback
        let request = session.request(STDemoUserEndpoint(id: 1), configuration: configuration)
        return request.responsePublisher
    }

    /// 请求示例用户。
    func requestUser(id: Int) -> AnyPublisher<STDemoUser, STBaseError> {
        return self.st_getPublisher(url: "/users/\(id)", responseType: STDemoUser.self)
    }
}

// MARK: - 示例页面

final class STNetworkDemoViewController: SkeletonDemoViewController {

    private let viewModel = STNetworkDemoViewModel()
    private var cancellables = Set<AnyCancellable>()

    override var demoTitle: String { "网络（Endpoint / ViewModel）" }

    override func viewDidLoad() {
        super.viewDidLoad()

        self.viewModel.onEvent = { [weak self] event in
            self?.appendLog("[ViewModel] \(event)")
        }

        self.addDescription("""
        1. STEndpoint 描述接口路径与所属服务，BaseURL 由宿主注入的 STAppConfiguration 命名端点解析；
        2. STHTTPSession.shared.st_request(endpoint, configuration:) 支持 async/await 直接拿到模型；
        3. STBaseViewModel 统一管理 loadingState / dataUpdated / errorPublisher；
        4. 演示端点内置 demo_user.json，命中本地 Mock，离线也可看到成功返回。
        """)

        self.addSection(title: "STEndpoint + STHTTPSession", actions: [
            ("解析 Endpoint URL", #selector(resolveEndpointURL)),
            ("async/await 请求（命中本地 Mock）", #selector(requestWithAsyncAwait)),
            ("真实网络请求（无 Mock，观察错误分支）", #selector(requestWithoutMock))
        ])
        self.addSection(title: "STBaseViewModel", actions: [
            ("Publisher 请求并观察 loadingState", #selector(requestWithViewModel))
        ])
        self.addLogView(height: 260)
    }

    // MARK: - 动作

    /// 从容器解析宿主启动时注入的配置快照；未注册时使用空 fallback，便于演示错误分支。
    private var configuration: STAppConfiguration {
        (try? STContainer.shared.resolve(AppRuntimeInfo.self))?.configuration ?? .fallback
    }

    @objc private func resolveEndpointURL() {
        do {
            let endpoint = STDemoUserEndpoint(id: 1)
            let url = try endpoint.makeURL(configuration: self.configuration)
            self.appendLog("Endpoint URL: \(url.absoluteString)")
        } catch {
            self.appendLog("Endpoint URL 解析失败：\(error.localizedDescription)")
        }
    }

    @objc private func requestWithAsyncAwait() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.appendLog("开始 async/await 请求…")
            do {
                let user = try await STHTTPSession.shared.st_request(
                    STDemoUserEndpoint(id: 1),
                    configuration: self.configuration
                )
                self.appendLog("成功：id=\(user.id ?? 0), name=\(user.name ?? "-"), role=\(user.role ?? "-")")
            } catch {
                self.appendLog("失败：\(error.localizedDescription)")
            }
        }
    }

    @objc private func requestWithoutMock() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.appendLog("开始真实网络请求…")
            do {
                let user = try await STHTTPSession.shared.st_request(
                    STDemoLiveEndpoint(id: 1),
                    configuration: self.configuration,
                    requestConfig: STRequestConfig(timeoutInterval: 8, showLoading: false, showError: false)
                )
                self.appendLog("成功：id=\(user.id ?? 0), name=\(user.name ?? "-")")
            } catch {
                self.appendLog("失败（示例域名为占位地址，属预期）：\(error.localizedDescription)")
            }
        }
    }

    @objc private func requestWithViewModel() {
        self.cancellables.removeAll()

        self.viewModel.dataUpdated
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.appendLog("[dataUpdated] 收到数据更新信号")
            }
            .store(in: &self.cancellables)

        self.viewModel.requestUser(id: 1)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                switch completion {
                case .finished:
                    self?.appendLog("[Publisher] finished")
                case .failure(let error):
                    self?.appendLog("[Publisher] failure: \(error.errorDescription ?? "未知错误")")
                }
            }, receiveValue: { [weak self] user in
                self?.appendLog("[Publisher] value: id=\(user.id ?? 0), name=\(user.name ?? "-"), role=\(user.role ?? "-")")
            })
            .store(in: &self.cancellables)
    }
}
