package dapr_cangjie_sdk.client

internal class BulkPublishRequest {
    public BulkPublishRequest(
        public var entryId: String,
        public var event: DataModel,
        public var contentType: String
    ) {}
}

extend BulkPublishRequest <: Serializable<BulkPublishRequest> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("entryId", entryId))
            .add(Field("event", event))
            .add(field("contentType", contentType))
    }
    public static func deserialize(
        dm: DataModel
    ): BulkPublishRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return BulkPublishRequest( 
            String.deserialize(dms.get("entryId")),
            dms.get("data"),
            String.deserialize(dms.get("contentType"))
        )
    }
}