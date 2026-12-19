//
//  SkeletonDemoViewController.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import UIKit
import STBaseProject

/// 骨架示例页公共外壳：统一导航栏标题、滚动容器与日志输出区域。
///
/// 子类只需在 `viewDidLoad` 中调用 `addDescription` / `addSection` / `addLogView` 组装内容。
class SkeletonDemoViewController: BaseViewController {

    private let scrollView = UIScrollView()
    private let stackView = UIStackView()
    private let logTextView = UITextView()
    private var logLines: [String] = []

    /// 子类返回页面标题。
    var demoTitle: String { "" }

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    convenience init() {
        self.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.titleLabel.text = self.demoTitle
        self.buildLayout()
    }

    // MARK: - 内容组装

    /// 添加一段说明文字。
    func addDescription(_ text: String) {
        let label = UILabel()
        label.numberOfLines = 0
        label.text = text
        label.textColor = .secondaryLabel
        label.font = UIFont.st_preferredFont(ofSize: 13, forTextStyle: .footnote)
        label.adjustsFontForContentSizeCategory = true
        self.stackView.addArrangedSubview(label)
    }

    /// 添加分组标题与一组按钮。
    func addSection(title: String, actions: [(String, Selector)]) {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = STTypography.headline.font(compatibleWith: titleLabel.traitCollection)
        titleLabel.adjustsFontForContentSizeCategory = true
        self.stackView.addArrangedSubview(titleLabel)

        for action in actions {
            let button = self.makeButton(title: action.0)
            button.addTarget(self, action: action.1, for: .touchUpInside)
            self.stackView.addArrangedSubview(button)
        }
    }

    /// 添加单个闭包按钮，适用于按钮列表在运行时动态生成的场景。
    func addButton(title: String, handler: @escaping () -> Void) {
        let button = self.makeButton(title: title)
        button.addAction(UIAction { _ in handler() }, for: .touchUpInside)
        self.stackView.addArrangedSubview(button)
    }

    /// 把自定义视图添加到内容栈。
    func addContent(_ view: UIView) {
        self.stackView.addArrangedSubview(view)
    }

    /// 在页面底部添加日志区域。
    func addLogView(height: CGFloat = 220) {
        self.stackView.addArrangedSubview(self.logTextView)
        self.logTextView.heightAnchor.constraint(equalToConstant: height).isActive = true
    }

    /// 追加一条日志并滚动到底部。
    func appendLog(_ message: String) {
        let line = "[\(Self.timeString())] \(message)"
        self.logLines.append(line)
        if self.logLines.count > 120 {
            self.logLines.removeFirst(self.logLines.count - 120)
        }
        self.logTextView.text = self.logLines.joined(separator: "\n")
        let range = NSRange(location: max(self.logTextView.text.count - 1, 0), length: 1)
        self.logTextView.scrollRangeToVisible(range)
    }

    // MARK: - 私有

    private func buildLayout() {
        self.scrollView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(self.scrollView)

        self.stackView.translatesAutoresizingMaskIntoConstraints = false
        self.stackView.axis = .vertical
        self.stackView.alignment = .fill
        self.stackView.spacing = 12
        self.scrollView.addSubview(self.stackView)

        self.logTextView.isEditable = false
        self.logTextView.isScrollEnabled = true
        self.logTextView.font = UIFont.st_preferredMonospacedFont(ofSize: 12)
        self.logTextView.adjustsFontForContentSizeCategory = true
        self.logTextView.backgroundColor = .secondarySystemBackground
        self.logTextView.layer.cornerRadius = 8
        self.logTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        self.logTextView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            self.scrollView.topAnchor.constraint(equalTo: self.view.topAnchor),
            self.scrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 16),
            self.scrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -16),
            self.scrollView.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            self.stackView.topAnchor.constraint(equalTo: self.scrollView.contentLayoutGuide.topAnchor, constant: 12),
            self.stackView.leadingAnchor.constraint(equalTo: self.scrollView.contentLayoutGuide.leadingAnchor),
            self.stackView.trailingAnchor.constraint(equalTo: self.scrollView.contentLayoutGuide.trailingAnchor),
            self.stackView.bottomAnchor.constraint(equalTo: self.scrollView.contentLayoutGuide.bottomAnchor, constant: -12),
            self.stackView.widthAnchor.constraint(equalTo: self.scrollView.frameLayoutGuide.widthAnchor)
        ])
        self.applyLiquidGlassScrollLayout(self.scrollView)
    }

    private func makeButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.contentHorizontalAlignment = .left
        button.titleLabel?.font = UIFont.st_preferredFont(ofSize: 15, forTextStyle: .body, weight: .medium)
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        button.setTitle(title, for: .normal)
        return button
    }

    private static func timeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: Date())
    }
}
