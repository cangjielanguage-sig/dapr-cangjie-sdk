package dapr_cangjie_sdk.client

import serialization.serialization.*

internal class BulkPublishRequest <: Serializable<BulkPublishRequest> {
    public BulkPublishRequest(
        public var entryId: String,
        public var event: DataModel,
        public var contentType: String
    ) {}

    public func serialize(): DataModel {
        DataModelStruct()
            .add(field<String>("entryId", entryId))
            .add(Field("event", event))
            .add(field<String>("contentType", contentType))
    }

    public static func deserialize(dm: DataModel): BulkPublishRequest {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        BulkPublishRequest(
            String.deserialize(dms.get("entryId")),
            dms.get("event"),
            String.deserialize(dms.get("contentType"))
        )
    }
}