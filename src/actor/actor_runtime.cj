package dapr_cangjie_sdk.actor

public class ActorRuntime {
    private let actorManagers = ConcurrentHashMap<String, ActorManager>()
    public let config = ActorRuntimeConfig()
    public ActorRuntime(
        private let daprClient: DaprClient
    ) {

    }

    private func getActorManager(actorType: String): ActorManager {
        return actorManagers.get(actorType).getOrThrow { =>
            IllegalArgumentException("actor type '${actorType}' is not registered with actor runtime")
        }
    }

    public func deactivate(
        actorType: String,
        actorId: String
    ): Unit {
        getActorManager(actorType).deactivateActor(actorId)
    }
    
    public func invokeMethod(
        actorType: String,
        actorId: String,
        method: String
    ): Unit {
        invokeMethodRaw(actorType, actorId, method)
    }

    public func invokeMethod<TA>(
        actorType: String,
        actorId: String,
        method: String,
        arg: TA
    ): Unit where TA <: Serializable<TA> {
        invokeMethodRaw(actorType, actorId, method, arg.serialize())
    }

    public func invokeMethodAs<TR>(
        actorType: String,
        actorId: String,
        method: String
    ): TR where TR <: Serializable<TR> {
        return TR.deserialize(invokeMethodRaw(actorType, actorId, method))
    }

    public func invokeMethodAs<TA, TR>(
        actorType: String,
        actorId: String,
        method: String,
        arg: TA
    ): TR where TA <: Serializable<TA>, TR <: Serializable<TR> {
        return TR.deserialize(invokeMethodRaw(actorType, actorId, method, arg.serialize()))
    }
    
    public func invokeMethodRaw(
        actorType: String,
        actorId: String,
        method: String
    ): DataModel {
        return invokeMethodRaw(actorType, actorId, method, DataModelNull())
    }

    public func invokeMethodRaw(
        actorType: String,
        actorId: String,
        method: String,
        arg: DataModel
    ): DataModel {
        let m = getActorManager(actorType)
        m.activateActor(actorId)
        return m.invokeMethod(actorId, method, arg)
    }

    public func invokeReminder(
        actorType: String,
        actorId: String,
        reminderName: String,
        reminder: ActorReminder
    ): Unit {
        getActorManager(actorType)
            .invokeReminder(actorId, reminderName, reminder)
    }

    public func invokeTimer(
        actorType: String,
        actorId: String,
        timerName: String,
        timer: ActorTimer
    ): Unit {
        getActorManager(actorType)
            .invokeTimer(actorId, timerName, timer)
    }

    public func registerActor(actorType: String, actorFactory: (ActorRuntimeContext, String) -> AbstractActor): Unit {
        actorManagers[actorType] = ActorManager(ActorRuntimeContext(
            this,
            actorType,
            daprClient,
            actorFactory,
            DaprStateProvider(daprClient)
        ))
        config.addRegisteredActor(actorType)
    }

    public func registerActor(actorType: String, actorTypeConfig: ActorTypeConfig, actorFactory: (ActorRuntimeContext, String) -> AbstractActor): Unit {
        actorManagers[actorType] = ActorManager(ActorRuntimeContext(
            this,
            actorType,
            daprClient,
            actorFactory,
            DaprStateProvider(daprClient)
        ))
        actorTypeConfig.actors = ArrayList([actorType])
        config.addRegisteredActor(actorType)
        config.addActorTypeConfig(actorTypeConfig)
    }
}