package dapr_cangjie_sdk.actor

public class ActorTypeConfig {
    public var actors = ArrayList<String>()
    public var actorIdleTimeout = None<Duration>
    public var actorScanInterval = None<Duration>
    public var drainOngoingCallTimeout = None<Duration>
    public var drainRebalancedActors = None<Bool>
    public var reentrancy = None<ActorReentrancyConfig>
}

extend ActorTypeConfig <: Serializable<ActorTypeConfig> {
    public func serialize(): DataModel {
        let config = DataModelStruct()
            .add(field("entities", actors))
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
        return config
    }
    public static func deserialize(_: DataModel): ActorTypeConfig {
        throw UnsupportedException()
    }
}