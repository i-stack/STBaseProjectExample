//
//  STSecurityDemoViewController.swift
//  STBaseProjectExample
//
//  Created by 寒江孤影 on 2026/12/19.
//

import UIKit
import STBaseProject

/// 演示：Keychain 安全存储与 `STCryptoService` 加解密 / 签名。
final class STSecurityDemoViewController: SkeletonDemoViewController {

    private let tokenKey = "skeleton.demo.accessToken"
    private let secretKey = "st-demo-secret-key"

    override var demoTitle: String { "安全（STSecurity）" }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.addDescription("""
        - 敏感数据统一使用 STKeychainHelper 存取，不要写入 UserDefaults；
        - 加解密与签名使用 STCryptoService，默认算法为 AES-256-GCM。
        """)

        self.addSection(title: "STKeychainHelper", actions: [
            ("保存 Token", #selector(saveToken)),
            ("读取 Token", #selector(loadToken)),
            ("删除 Token", #selector(deleteToken))
        ])
        self.addSection(title: "STCryptoService", actions: [
            ("AES-256-GCM 加密并解密", #selector(cryptoRoundTrip)),
            ("HMAC-SHA256 签名并验签", #selector(signatureRoundTrip))
        ])
        self.addLogView()
    }

    @objc private func saveToken() {
        let token = "token-\(Int(Date().timeIntervalSince1970))"
        do {
            try STKeychainHelper.st_save(self.tokenKey, value: token)
            self.appendLog("已保存到 Keychain：\(token)")
        } catch {
            self.appendLog("保存失败：\(error.localizedDescription)")
        }
    }

    @objc private func loadToken() {
        do {
            if let token = try STKeychainHelper.st_load(self.tokenKey) {
                self.appendLog("读取成功：\(token)")
            } else {
                self.appendLog("Keychain 中不存在该 Token")
            }
        } catch {
            self.appendLog("读取失败：\(error.localizedDescription)")
        }
    }

    @objc private func deleteToken() {
        do {
            try STKeychainHelper.st_delete(self.tokenKey)
            self.appendLog("已删除：exists=\(STKeychainHelper.st_exists(self.tokenKey))")
        } catch {
            self.appendLog("删除失败：\(error.localizedDescription)")
        }
    }

    @objc private func cryptoRoundTrip() {
        let plainText = "Hello STBaseProject"
        do {
            let encrypted = try STCryptoService.st_encryptString(plainText, keyString: self.secretKey)
            let decrypted = try STCryptoService.st_decryptToString(encrypted, keyString: self.secretKey)
            self.appendLog("明文：\(plainText)")
            self.appendLog("密文长度：\(encrypted.count) bytes")
            self.appendLog("解密结果：\(decrypted)，是否一致：\(decrypted == plainText)")
        } catch {
            self.appendLog("加解密失败：\(error.localizedDescription)")
        }
    }

    @objc private func signatureRoundTrip() {
        let payload = Data("demo-payload".utf8)
        let timestamp = Date().timeIntervalSince1970
        let signature = STCryptoService.st_signData(payload, secret: self.secretKey, timestamp: timestamp)
        let isValid = STCryptoService.st_verifySignature(
            payload,
            signature: signature,
            secret: self.secretKey,
            timestamp: timestamp
        )
        self.appendLog("signature: \(signature)")
        self.appendLog("验签结果：\(isValid)")
    }
}
