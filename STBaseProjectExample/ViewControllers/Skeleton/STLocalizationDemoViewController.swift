//
//  STLocalizationDemoViewController.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import UIKit
import STBaseProject

/// 演示：启动时恢复语言、运行时切换语言，以及 `STBaseViewController` 的视图树刷新。
final class STLocalizationDemoViewController: SkeletonDemoViewController {

    private let sampleLabel = STLabel()

    override var demoTitle: String { "本地化（STLocalizable）" }

    override func viewDidLoad() {
        super.viewDidLoad()

        self.addDescription("""
        - 启动阶段调用 Bundle.st_configureLocalization() 安装本地化并恢复上次语言；
        - 切换语言会发送 Notification.Name.stLanguageDidChange，STLabel 等实现 STLocalizable 的控件
          可通过 STBaseViewController.st_updateLocalizedTexts() 自动刷新；
        - 切换后返回上一页，导航栏标题与示例文案会同步更新。
        """)

        self.sampleLabel.localizedText = "skeleton.localization.sample"
        self.sampleLabel.numberOfLines = 0
        self.sampleLabel.font = UIFont.st_preferredFont(ofSize: 16, forTextStyle: .body, weight: .semibold)
        self.sampleLabel.adjustsFontForContentSizeCategory = true
        self.addContent(self.sampleLabel)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.languageDidChange),
            name: .stLanguageDidChange,
            object: nil
        )

        self.addSection(title: "切换语言", actions: [
            ("切换为简体中文（zh-Hans）", #selector(switchToChinese)),
            ("切换为 English（en）", #selector(switchToEnglish)),
            ("跟随系统（清除自定义语言）", #selector(followSystem))
        ])
        self.addSection(title: "查询", actions: [
            ("打印当前语言与可用语言列表", #selector(logLanguages)),
            ("刷新本地化文案 st_updateLocalizedTexts()", #selector(refreshLocalizedTexts))
        ])
        self.addLogView(height: 160)
    }

    @objc private func switchToChinese() {
        Bundle.st_setCustomLanguage("zh-Hans")
    }

    @objc private func switchToEnglish() {
        Bundle.st_setCustomLanguage("en")
    }

    @objc private func followSystem() {
        Bundle.st_clearCustomLanguage()
    }

    @objc private func languageDidChange() {
        self.appendLog("语言已切换，当前：\(Bundle.st_getCurrentLanguage() ?? "跟随系统")")
        self.appendLog("示例文案：\(self.sampleLabel.text ?? "")")
    }

    @objc private func logLanguages() {
        self.appendLog("系统首选语言：\(Bundle.st_getSystemLanguage())")
        self.appendLog("当前自定义语言：\(Bundle.st_getCurrentLanguage() ?? "跟随系统")")
        let languages = STSupportedLanguage.getAvailableLanguages()
        self.appendLog("可用语言：\(languages.map { "\($0.languageCode)(\($0.displayName))" }.joined(separator: ", "))")
    }

    @objc private func refreshLocalizedTexts() {
        self.st_updateLocalizedTexts()
        self.appendLog("已调用 st_updateLocalizedTexts()，示例文案：\(self.sampleLabel.text ?? "")")
    }
}
