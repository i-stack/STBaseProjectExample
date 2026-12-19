//
//  AppEnvironmentTests.swift
//  STBaseProjectExampleTests
//

import Foundation
import Testing
@testable import STBaseProjectExample
import STBaseProject

struct AppEnvironmentTests {

    @Test func demoConfigurationProvidesExpectedValues() throws {
        let configuration = AppEnvironment.configuration

        #expect(AppEnvironment.environmentName == "Demo")
        #expect(
            try configuration.endpoint(AppEnvironment.endpointKey).absoluteString
                == "https://dev-api.example.com"
        )
        #expect(
            try configuration.endpoint(AppEnvironment.userEndpointKey).absoluteString
                == "https://dev-user.example.com"
        )
        #expect(try configuration.credential(AppEnvironment.credentialKey) == "dev-placeholder-key")
        #expect(
            try configuration.credential(AppEnvironment.userCredentialKey)
                == "dev-user-placeholder-key"
        )
        #expect(configuration.minimumLogLevel == .debug)
        #expect(configuration.httpLogEnabled)
    }

    @Test func servicesModuleRegistersInjectedConfiguration() throws {
        let container = STContainer()
        let configuration = STAppConfiguration(
            endpoints: ["main": URL(string: "https://staging-api.example.com")!],
            credentials: ["main": "staging-main-key"],
            minimumLogLevel: .info,
            httpLogEnabled: true
        )
        let module = AppServicesModule(
            environmentName: AppEnvironment.environmentName,
            configuration: configuration
        )

        module.registerServices(in: container)
        let info = try container.resolve(AppRuntimeInfo.self)

        #expect(info.environmentName == AppEnvironment.environmentName)
        #expect(
            try info.configuration.endpoint("main").absoluteString
                == "https://staging-api.example.com"
        )
        #expect(try info.configuration.credential("main") == "staging-main-key")
    }
}
