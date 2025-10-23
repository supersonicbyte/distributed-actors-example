# Distributed Actors Example

A simple Swift distributed actors example with one orchestrator and two worker nodes.

## Architecture

- **Orchestrator Node**: Coordinates work distribution across workers
- **Worker Node 1**: Processes tasks assigned by the orchestrator
- **Worker Node 2**: Processes tasks assigned by the orchestrator

## Build

```bash
swift build
```

## Run

Open three terminal windows and run each command:

### Terminal 1 - Orchestrator
```bash
swift run DistributedActorExample orchestrator
```

### Terminal 2 - Worker 1
```bash
swift run DistributedActorExample worker1
```

### Terminal 3 - Worker 2
```bash
swift run DistributedActorExample worker2
```

## How It Works

1. Each node starts its own cluster system on a different port
2. Workers listen for tasks from the orchestrator
3. The orchestrator distributes tasks among available workers
4. Workers process tasks and return results
5. The orchestrator collects and displays all results

## Ports

- Orchestrator: 7339
- Worker 1: 7337
- Worker 2: 7338
