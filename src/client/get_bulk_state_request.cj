package dapr_cangjie_sdk.client

internal class GetBulkStateRequest {
    public GetBulkStateRequest(
        public var keys: Array<String>,
        public var parallelism: Int
    ) {}
}

extend GetBulkStateRequest <: Serializable<GetBulkStateRequest> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("keys", keys))
            .add(field("parallelism", parallelism))
    }
    public static func deserialize(
        dm: DataModel
    ): GetBulkStateRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return GetBulkStateRequest( 
            Array<String>.deserialize(dms.get("keys")),
            Int.deserialize(dms.get("parallelism"))
        )
    }
}