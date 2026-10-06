import Darwin

let tests = credentialBlobTests() + profileRegistryTests() + registryCodecTests()
    + sleepGuardPolicyTests()
    + credentialStoreTests()
    + journalCodecTests() + switchStateMachineTests() + durableFileTests()
    + spikeStoreTests() + appServerProtocolTests() + codexLoginSessionTests()
    + processClassifierTests()
    + targetCredentialValidatorTests() + recoveryPlannerTests()
    + recoveryCoordinatorTests() + switchCoordinatorTests()
    + profileCaptureCoordinatorTests() + profileRemovalTests()
    + cliApplicationTests() + manualTokenUseTests() + menuBarViewModelTests()
    + safeRendererTests() + claudeUsageTests() + resetCountdownTests()
    + workStatusPresentationTests()
    + menuBarAlertPresentationTests()
let arguments = Array(CommandLine.arguments.dropFirst())
guard arguments.count.isMultiple(of: 2),
      stride(from: 0, to: arguments.count, by: 2).allSatisfy({ arguments[$0] == "--filter" }) else {
    print("usage: codex-account-core-tests [--filter <name substring>]...")
    exit(64)
}
let filters = stride(from: 0, to: arguments.count, by: 2).map { arguments[$0 + 1] }
let selectedTests = filters.isEmpty ? tests : tests.filter { test in
    filters.contains { test.name.contains($0) }
}
guard !selectedTests.isEmpty else {
    print("FAIL no tests matched the requested filters")
    exit(64)
}
var failureCount = 0

for test in selectedTests {
    do {
        try await test.body()
        print("PASS \(test.name)")
    } catch {
        failureCount += 1
        print("FAIL \(test.name): \(error)")
    }
}

guard failureCount == 0 else {
    exit(1)
}

print("PASS \(selectedTests.count) tests")
