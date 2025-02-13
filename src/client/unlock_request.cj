package dapr_cangjie_sdk.client

public class UnlockRequest {
    public UnlockRequest(
        public var resourceId: String,
        public var lockOwner: String
    ) {}
}

extend UnlockRequest <: Serializable<UnlockRequest> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("resourceId", resourceId))
            .add(field("lockOwner", lockOwner))
    }
    public static func deserialize(
        dm: DataModel
    ): UnlockRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return UnlockRequest( 
            String.deserialize(dms.get("resourceId")),
            String.deserialize(dms.get("lockOwner"))
        )
    }
}