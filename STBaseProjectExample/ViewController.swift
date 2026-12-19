//
//  ViewController.swift
//  STBaseProject_Example
//
//  Created by 寒江孤影 on 2022/8/4.
//

import UIKit
import STBaseProject

class ViewController: BaseViewController {

    private struct DemoItem {
        let title: String
        let action: () -> Void
    }

    private struct DemoSection {
        let title: String
        let items: [DemoItem]
    }

    private var sections: [DemoSection] = []
    private let bottomSheetTransitionDelegate = STBottomSheetTransitionDelegate()

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!

    override func viewDidLoad() {
        super.viewDidLoad()
        self.titleLabel.text = "导航目录"
        self.topConstraint.constant = 0
        self.tableView.tableFooterView = UIView()
        self.applyLiquidGlassScrollLayout(self.tableView)
        self.configData()
    }

    private func configData() {
        self.sections = [
            DemoSection(title: "骨架示例", items: [
                // 演示：骨架示例页统一通过 STRouter 打开，路由在 AppRouteModule 启动时注册
                self.routeItem("启动与环境配置", path: "/skeleton/config"),
                self.routeItem("网络请求（Endpoint / ViewModel）", path: "/skeleton/network"),
                self.routeItem("路由（STRouter）", path: "/skeleton/router"),
                self.routeItem("安全（Keychain / 加密 / 签名）", path: "/skeleton/security"),
                self.routeItem("本地化（语言切换）", path: "/skeleton/localization")
            ]),
            DemoSection(title: "组件示例", items: [
                self.pushItem("hud 测试") { STHudViewController(nibName: "STHudViewController", bundle: nil) },
                self.pushItem("log 测试") { STLogViewController() },
                self.pushItem("STBtn 测试") { STBtnTestViewController() },
                self.pushItem("STView 测试") { STViewTestViewController() },
                self.pushItem("文本控件测试") { STTextControlsTestViewController() },
                self.pushItem("TabBar 测试") { STTabBarTestViewController() },
                self.pushItem("Log/HUD 背景测试") { STLogAndHUDTestViewController() },
                self.pushItem("STTimer 功能测试") { STTimerTestViewController() },
                self.pushItem("Shimmer 动画测试") { STShimmerTextViewTestViewController() },
                DemoItem(title: "BottomSheet测试") { [weak self] in
                    self?.presentBootSheet()
                },
                self.pushItem("内购功能测试") { STApplePurchaseTestViewController() }
            ])
        ]

        self.tableView.reloadData()
    }

    private func routeItem(_ title: String, path: String) -> DemoItem {
        DemoItem(title: title) {
            if !STRouter.shared.open(path) {
                STLog("路由未打开：\(path)", level: .warning)
            }
        }
    }

    private func pushItem(_ title: String, factory: @escaping () -> UIViewController) -> DemoItem {
        DemoItem(title: title) { [weak self] in
            self?.navigationController?.pushViewController(factory(), animated: true)
        }
    }

    private func presentBootSheet() {
        let detailVC = STBottomSheetTestViewController()
        detailVC.modalPresentationStyle = .custom
        detailVC.transitioningDelegate = self.bottomSheetTransitionDelegate
        self.present(detailVC, animated: true)
    }
}

extension ViewController: UITableViewDelegate, UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return self.sections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.sections[section].items.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return self.sections[section].title
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ViewControllerCell")
            ?? UITableViewCell(style: .default, reuseIdentifier: "ViewControllerCell")
        cell.selectionStyle = .none
        cell.backgroundColor = .clear

        var config = UIListContentConfiguration.cell()
        config.text = self.sections[indexPath.section].items[indexPath.row].title
        cell.contentConfiguration = config
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.sections[indexPath.section].items[indexPath.row].action()
    }
}
