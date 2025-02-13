package dapr_cangjie_sdk.client

internal class InvokeBindingRequest {
    public InvokeBindingRequest(
        public let data: DataModel,
        public let metadata: HashMap<String, String>,
        public let operation: String
    ) {}
}

extend InvokeBindingRequest <: Serializable<InvokeBindingRequest> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(Field("data", data))
            .add(field("metadata", metadata))
            .add(field("operation", operation))
    }
    public static func deserialize(
        dm: DataModel
    ): InvokeBindingRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return InvokeBindingRequest( 
            dms.get("data"),
            HashMap<String, String>.deserialize(dms.get("metadata")),
            String.deserialize(dms.get("operation"))
        )
    }
}