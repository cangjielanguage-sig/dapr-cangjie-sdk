package dapr_cangjie_sdk.client

public class LockRequest {
    public LockRequest(
        public var resourceId: String,
        public var lockOwner: String,
        public var expiryInSeconds: Int
    ) {}
}

extend LockRequest <: Serializable<LockRequest> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("resourceId", resourceId))
            .add(field("lockOwner", lockOwner))
            .add(field("expiryInSeconds", expiryInSeconds))
    }
    public static func deserialize(
        dm: DataModel
    ): LockRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return LockRequest( 
            String.deserialize(dms.get("resourceId")),
            String.deserialize(dms.get("lockOwner")),
            Int64.deserialize(dms.get("expiryInSeconds"))
        )
    }
}