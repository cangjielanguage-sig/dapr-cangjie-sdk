package dapr_cangjie_sdk.actor

internal class DaprStateProvider {
    internal DaprStateProvider(
        private let daprClient: DaprClient
    ) {}

    internal func load(
        actorType: String,
        actorId: String,
        stateName: String
    ): ?DataModel {
        return daprClient.getActorState(actorType, actorId, stateName)
    }

    internal func apply(
        actorType: String,
        actorId: String,
        stateChanges: Array<ActorStateChange>
    ): Unit {
        if (stateChanges.size <= 0) {
            return
        }
        daprClient.saveActorStateTransactionally(
            actorType,
            actorId,
            stateChanges |> map { change =>
                match (change) {
                    case Upsert(key, value) => ActorStateOperation(
                        StateOperationType.Upsert,
                        ActorStateOperationRequest(key, value, None)
                    )
                    case Delete(key) => ActorStateOperation(
                        StateOperationType.Delete,
                        ActorStateOperationRequest(key, None, None)
                    )
                }
            } |> collectArray
        )
    }
}