import Distributed
import DistributedCluster
import Foundation
import Vapor

// curl -X POST http://localhost:8080/work -H "Content-Type: application/json" -d '{"task": "Hello NetWork!"}'

@main
struct DistributedActorExample {
    static func main() async throws {
        // Get the node type from command line arguments
        let args = CommandLine.arguments
        guard args.count > 1 else {
            print("Usage: DistributedActorExample <orchestrator|worker1|worker2>")
            return
        }

        let nodeType = args[1]

        switch nodeType {
        case "orchestrator":
            try await runOrchestrator()
        case "worker1":
            try await runWorker(name: "Worker-1", port: 7337)
        case "worker2":
            try await runWorker(name: "Worker-2", port: 7338)
        default:
            print("Unknown node type: \(nodeType)")
            print("Use: orchestrator, worker1, or worker2")
        }
    }

    static func runOrchestrator() async throws {
        print("=== Starting Orchestrator Node ===")

        let system = await ClusterSystem("OrchestratorSystem") { settings in
            settings.endpoint.host = "127.0.0.1"
            settings.endpoint.port = 7339
        }

        let orchestrator = Orchestrator(actorSystem: system)
        try? await orchestrator.listen()

        // Wait for workers to connect
        print("[Orchestrator] Waiting for workers to connect...")
        try await Task.sleep(for: .seconds(3))

        print("[Orchestrator] Starting HTTP server...")


        var env = try Environment.detect()
        // Clear the arguments so Vapor doesn't try to parse them
        env.arguments.removeFirst()
        // Start HTTP server
        let app = try await Application.make(env)

        // Configure routes
        app.post("work") { req async throws -> String in
            struct WorkRequest: Content {
                let task: String
            }

            let workRequest = try req.content.decode(WorkRequest.self)
            print("[HTTP] Received work request: \(workRequest.task)")

            let result = try await orchestrator.work(task: workRequest.task)

            if let result {
                return result
            } else {
                return "Failed to process the task"
            }
        }

        app.http.server.configuration.hostname = "127.0.0.1"
        app.http.server.configuration.port = 8080

        print("[HTTP] Server starting on http://127.0.0.1:8080")

        try await app.execute()
    }

    static func runWorker(name: String, port: Int) async throws {
        print("=== Starting \(name) Worker Node ===")

        let system = await ClusterSystem("\(name)System") { settings in
            settings.endpoint.host = "127.0.0.1"
            settings.endpoint.port = port
            settings.discovery = .init(static: [.init(host: "127.0.0.1", port: 7339)])
        }

        let worker = Worker(name: name, actorSystem: system)

        await system.receptionist.checkIn(worker, with: .worker)

        print("[\(name)] Worker started and ready for tasks")

        try await system.terminated
    }
}
