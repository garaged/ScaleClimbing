import Foundation
import MusicTheoryCore

public final class UserDefaultsLearningProgressStore: LearningProgressStore {
    private let defaults: UserDefaults
    private let key: String
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(
        defaults: UserDefaults = .standard,
        key: String = "org.garaged.ScaleClimbing.learningProgress"
    ) {
        self.defaults = defaults
        self.key = key
    }

    public func load() -> LearningProgress {
        guard
            let data = defaults.data(forKey: key),
            let progress = try? decoder.decode(LearningProgress.self, from: data)
        else {
            return LearningProgress()
        }
        return progress
    }

    private func hasKnownRecordFields(_ value: Any?) -> Bool {
        func isKnownRecord(_ value: Any) -> Bool {
            guard let record = value as? [String: Any] else { return false }
            return Set(record.keys) == Set(["level", "nextReviewDate"])
        }
        // Codable may represent non-String dictionary keys as alternating entries.
        if let entries = value as? [Any] {
            guard entries.count.isMultiple(of: 2) else { return false }
            return stride(from: 0, to: entries.count, by: 2).allSatisfy {
                entries[$0] is String && isKnownRecord(entries[$0 + 1])
            }
        }
        if let entries = value as? [String: Any] {
            return entries.values.allSatisfy(isKnownRecord)
        }
        return false
    }

    public func save(_ progress: LearningProgress) {
        // Never replace data that this version cannot faithfully read. This also
        // protects payloads written by newer versions with additional top-level keys.
        if let existing = defaults.object(forKey: key) {
            guard let data = existing as? Data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  Set(json.keys) == Set(["records", "accessibility"]),
                  let accessibility = json["accessibility"] as? [String: Any],
                  Set(accessibility.keys) == Set(["simplifiedExplanations", "largeControls"]),
                  hasKnownRecordFields(json["records"]),
                  (try? decoder.decode(LearningProgress.self, from: data)) != nil
            else { return }
        }
        guard let data = try? encoder.encode(progress) else { return }
        defaults.set(data, forKey: key)
    }
}

public final class InMemoryLearningProgressStore: LearningProgressStore {
    public var progress: LearningProgress

    public init(progress: LearningProgress = LearningProgress()) {
        self.progress = progress
    }

    public func load() -> LearningProgress { progress }

    public func save(_ progress: LearningProgress) {
        self.progress = progress
    }
}
