package dapr_cangjie_sdk.client

public class StateTransactionRequest {
    public StateTransactionRequest(
        public var operations: Array<StateOperation>,
        public var metadata: ?HashMap<String, String>
    ) {}
}

extend StateTransactionRequest <: Serializable<StateTransactionRequest> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("operations", operations))
            .add(field("metadata", metadata))
    }
    public static func deserialize(
        dm: DataModel
    ): StateTransactionRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return StateTransactionRequest( 
            Array<StateOperation>.deserialize(dms.get("operations")),
            Option<HashMap<String, String>>.deserialize(dms.get("metadata"))
        )
    }
}



public class StateOperation {
    public StateOperation(
        public var operation: StateOperationType,
        public var request: StateOperationRequest
    ) {}
}

extend StateOperation <: Serializable<StateOperation> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("operation", operation))
            .add(field("request", request))
    }
    public static func deserialize(
        dm: DataModel
    ): StateOperation {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return StateOperation( 
            StateOperationType.deserialize(dms.get("operation")),
            StateOperationRequest.deserialize(dms.get("request"))
        )
    }
}

public enum StateOperationType {
    | Upsert
    | Delete
}

extend StateOperationType <: Serializable<StateOperationType> {
    public func serialize(): DataModel {
        return DataModelString(match (this) {
            case Upsert => "upsert"
            case Delete => "delete"
        })
    }
    public static func deserialize(
        dm: DataModel
    ): StateOperationType {
        let dms = match(dm) {
            case d: DataModelString => d
            case _ => throw Exception("this data is not DataModelString")
        }
        return match (dms.getValue()) {
            case "upsert" => Upsert
            case "delete" => Delete
            case unknown => throw Exception("unknown operation type ${unknown}")
        }
    }
}

public class StateOperationRequest {
    public StateOperationRequest(
        public var key: String,
        public var value: ?DataModel,
        public var etag: ?String,
        public var options: ?StateOptions,
        public var metadata: ?HashMap<String, String>
    ) {}
}

extend StateOperationRequest <: Serializable<StateOperationRequest> {
    public func serialize(): DataModel {
        let r = DataModelStruct()
            .add(field("key", key))
            .add(field("etag", etag))
            .add(field("options", options))
            .add(field("metadata", metadata))
        ifSome(value) { v =>
            r.add(Field("value", v))
        }
        return r
    }
    public static func deserialize(
        dm: DataModel
    ): StateOperationRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return StateOperationRequest( 
            String.deserialize(dms.get("key")),
            match (dms.get("value")) {
                case _: DataModelNull => None
                case other => other
            },
            Option<String>.deserialize(dms.get("etag")),
            Option<StateOptions>.deserialize(dms.get("options")),
            Option<HashMap<String,String>>.deserialize(dms.get("metadata")),
        )
    }
}