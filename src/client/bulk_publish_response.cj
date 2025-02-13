package dapr_cangjie_sdk.client

public class FailedEntry {
    public FailedEntry(
        public var entryId: String,
        public var error: String
    ) {}
}

extend FailedEntry <: Serializable<FailedEntry> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("entryId", entryId))
            .add(field("error", error))
    }
    public static func deserialize(
        dm: DataModel
    ): FailedEntry {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return FailedEntry( 
            String.deserialize(dms.get("entryId")),
            String.deserialize(dms.get("error"))
        )
    }
}

public class BulkPublishResponse {
    public BulkPublishResponse(
        public var failedEntries: Array<FailedEntry>
    ) {}
}

extend BulkPublishResponse <: Serializable<BulkPublishResponse> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("failedEntries", failedEntries))
    }
    public static func deserialize(
        dm: DataModel
    ): BulkPublishResponse {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return BulkPublishResponse( 
            Array<FailedEntry>.deserialize(dms.get("failedEntries"))
        )
    }
}