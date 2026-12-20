import Foundation

final class ReceivedVoiceTaskStore {
    private let baseDirectory: URL

    init?(appGroupSuite: String = AppGroupStore.suiteName) {
        guard let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupSuite) else {
            return nil
        }
        self.baseDirectory = root.appendingPathComponent("received_tasks", isDirectory: true)
        try? FileManager.default.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
    }

    func save(_ task: ReceivedVoiceTask) throws {
        let taskDir = baseDirectory.appendingPathComponent(task.task_id, isDirectory: true)
        try FileManager.default.createDirectory(at: taskDir, withIntermediateDirectories: true)
        let jsonURL = taskDir.appendingPathComponent("task.json")
        let data = try JSONEncoder().encode(task)
        try data.write(to: jsonURL, options: .atomic)
    }

    func delete(taskID: String) {
        let taskDir = baseDirectory.appendingPathComponent(taskID, isDirectory: true)
        try? FileManager.default.removeItem(at: taskDir)
    }

    func clearAll() {
        try? FileManager.default.removeItem(at: baseDirectory)
        try? FileManager.default.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
    }
}