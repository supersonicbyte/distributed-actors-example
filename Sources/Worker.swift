import Distributed
import DistributedCluster

public distributed actor Worker {
    public typealias ActorSystem = ClusterSystem

    let name: String

    init(name: String, actorSystem: ActorSystem) {
        self.actorSystem = actorSystem
        self.name = name
    }

    public distributed func work(_ task: String) async -> String {
        print("Worker: \(name) Processing task: \(task)")
        // Simulate some work
        try? await Task.sleep(for: .seconds(1))
        print("Worker: \(name) Completed: \(task)")

        return name + "_" + task
    }

    public distributed func getName() -> String {
        name
    }
}

public extension DistributedReception.Key {
    static var worker: DistributedReception.Key<Worker> {
        "worker"
    }
}
