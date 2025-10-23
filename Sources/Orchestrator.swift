import Distributed
import DistributedCluster

distributed actor Orchestrator {
    typealias ActorSystem = ClusterSystem

    var workers: [Worker] = []

    init(actorSystem: ActorSystem) {
        self.actorSystem = actorSystem
    }

    distributed func listen() async {
        Task {
            for await worker in await actorSystem.receptionist.listing(of: DistributedReception.Key<Worker>.worker) {
                workers.append(worker)
                print("Workert with name: \(try! await worker.getName()) connected to Orchestrator.")
            }
        }
    }

    distributed func work(task: String) async -> String? {
        // Some strategy to balance tasks among workers

        guard let worker = workers.randomElement() else {
            print("No workers available to process task: \(task)")
            return nil
        }

        return try? await worker.work(task)
    }
}
