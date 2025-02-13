package dapr_cangjie_sdk.client

public const metadataKeyTtlInSeconds = "ttlInSeconds"

public class ActorStateOperationRequest {
    public ActorStateOperationRequest(
        public var key: String,
        public var value: DataModel,
        public var metadata: ?HashMap<String, String>
    ) {}
}

extend ActorStateOperationRequest <: Serializable<ActorStateOperationRequest> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("key", key))
            .add(Field("value", value))
            .add(field("metadata", metadata))
    }
    public static func deserialize(
        dm: DataModel
    ): ActorStateOperationRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return ActorStateOperationRequest( 
            String.deserialize(dms.get("key")),
            dms.get("value"),
            Option<HashMap<String, String>>.deserialize(dms.get("metadata"))
        )
    }
}

public class ActorStateOperation {
    public ActorStateOperation(
        public var operation: String,
        public var request: ActorStateOperationRequest
    ) {}
}

extend ActorStateOperation <: Serializable<ActorStateOperation> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("operation", operation))
            .add(field("request", request))
    }
    public static func deserialize(
        dm: DataModel
    ): ActorStateOperation {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return ActorStateOperation( 
            String.deserialize(dms.get("operation")),
            ActorStateOperationRequest.deserialize(dms.get("request"))
        )
    }
}