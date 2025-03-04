package dapr_cangjie_sdk.actor

public class ActorRuntimeContext {
    ActorRuntimeContext(
        let actorRuntime: ActorRuntime,
        let actorType: String,
        let daprClient: DaprClient,
        let actorFactory: (ActorRuntimeContext, String) -> AbstractActor,
        let stateProvider: DaprStateProvider
    ) {}
}