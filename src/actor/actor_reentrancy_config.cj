package dapr_cangjie_sdk.actor

public class ActorReentrancyConfig {
    public var enabled = None<Bool>
    public var maxStackDepth = None<UInt64>
}

extend ActorReentrancyConfig <: Serializable<ActorReentrancyConfig> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("enabled", enabled))
            .add(field("maxStackDepth", maxStackDepth))
    }
    public static func deserialize(dm: DataModel): ActorReentrancyConfig {
        let dms = match (dm) {
            case v: DataModelStruct => v
            case _ => throw IllegalArgumentException("DataModel should be DataModelStruct")
        }
        let config = ActorReentrancyConfig()
        config.enabled = dms.get("enabled") |> Option<Bool>.deserialize
        config.maxStackDepth = dms.get("maxStackDepth") |> Option<UInt64>.deserialize
        return config
    }
}