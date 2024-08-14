package dapr_cangjie_sdk.client

import serialization.serialization.*

public class FailedEntry <: Serializable<FailedEntry> {
    public FailedEntry(
        public var entryId: String,
        public var error: String
    ) {}

    public func serialize(): DataModel {
        DataModelStruct()
            .add(field<String>("entryId", entryId))
            .add(field<String>("error", error))
    }

    public static func deserialize(dm: DataModel): FailedEntry {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        FailedEntry(
            String.deserialize(dms.get("entryId")),
            String.deserialize(dms.get("error"))
        )
    }
}

public class BulkPublishResponse <: Serializable<BulkPublishResponse> {
    public BulkPublishResponse(
        public var failedEntries: Array<FailedEntry>
    ) {}

    public func serialize(): DataModel {
        DataModelStruct()
            .add(field<Array<FailedEntry>>("failedEntries", failedEntries))
    }

    public static func deserialize(dm: DataModel): BulkPublishResponse {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        BulkPublishResponse(
            Array<FailedEntry>.deserialize(dms.get("failedEntries"))
        )
    }
}