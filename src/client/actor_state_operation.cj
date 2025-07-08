package dapr_cangjie_sdk.client

public const metadataKeyTtlInSeconds = "ttlInSeconds"

// remove unused warnings
let _ = { => metadataKeyTtlInSeconds }()

public class ActorStateOperationRequest {
    public ActorStateOperationRequest(
        public var key: String,
        public var value: ?DataModel,
        public var metadata: ?HashMap<String, String>
    ) {}
}

extend ActorStateOperationRequest <: Serializable<ActorStateOperationRequest> {
    public func serialize(): DataModel {
        let r = DataModelStruct()
            .add(field("key", key))
            .add(field("metadata", metadata))
        ifSome(value) { v =>
            r.add(Field("value", v))
        }
        return r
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
            match (dms.get("value")) {
                case _: DataModelNull => None
                case other => other
            },
            Option<HashMap<String, String>>.deserialize(dms.get("metadata"))
        )
    }
}

public class ActorStateOperation {
    public ActorStateOperation(
        public var operation: StateOperationType,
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
            StateOperationType.deserialize(dms.get("operation")),
            ActorStateOperationRequest.deserialize(dms.get("request"))
        )
    }
}