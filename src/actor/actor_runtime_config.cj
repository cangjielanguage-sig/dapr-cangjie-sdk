package dapr_cangjie_sdk.actor

public class ActorRuntimeConfig {
    internal let registeredActors = ArrayList<String>()
    public var actorIdleTimeout = None<Duration>
    public var actorScanInterval = None<Duration>
    public var drainOngoingCallTimeout = None<Duration>
    public var drainRebalancedActors = None<Bool>
    public var reentrancy = None<ActorReentrancyConfig>
    public var actorTypeConfigs = ArrayList<ActorTypeConfig>()

    internal func addRegisteredActor(actorType: String): Unit {
        registeredActors.add(actorType)
    }

    public func addActorTypeConfig(config: ActorTypeConfig): Unit {
        actorTypeConfigs.add(config)
    }
}

extend ActorRuntimeConfig <: Serializable<ActorRuntimeConfig> {
    public func serialize(): DataModel {
        let config = DataModelStruct()
            .add(field("entities", registeredActors))
        ifSome(actorIdleTimeout) { v =>
            config.add(field("actorIdleTimeout", v.toString()))
        }
        ifSome(actorScanInterval) { v =>
            config.add(field("actorScanInterval", v.toString()))
        }
        ifSome(drainOngoingCallTimeout) { v =>
            config.add(field("drainOngoingCallTimeout", v.toString()))
        }
        ifSome(drainRebalancedActors) { v =>
            config.add(field("drainRebalancedActors", v))
        }
        ifSome(reentrancy) { v =>
            config.add(field("reentrancy", v))
        }
        if (actorTypeConfigs.size > 0) {
            config.add(field("entitiesConfig", actorTypeConfigs))
        }
        return config
    }
    public static func deserialize(_: DataModel): ActorRuntimeConfig {
        throw UnsupportedException()
    }
}