package dapr_cangjie_sdk.client

public class ActorTimer {
    public ActorTimer(
        public var dueTime: ?String,
        public var period: ?String,
        public var ttl: ?String,
        public var data: DataModel,
        public var callback: ?String
    ) {}
}

extend ActorTimer <: Serializable<ActorTimer> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("dueTime", dueTime))
            .add(field("period", period))
            .add(field("ttl", ttl))
            .add(Field("data", data))
            .add(field("callback", callback))
    }
    public static func deserialize(
        dm: DataModel
    ): ActorTimer {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return ActorTimer( 
            Option<String>.deserialize(dms.get("dueTime")),
            Option<String>.deserialize(dms.get("period")),
            Option<String>.deserialize(dms.get("ttl")),
            dms.get("data"),
            Option<String>.deserialize(dms.get("callback"))
        )
    }
}