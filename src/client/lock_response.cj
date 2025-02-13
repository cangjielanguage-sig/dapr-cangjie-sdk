package dapr_cangjie_sdk.client

public class LockResponse {
    public LockResponse(
        public var success: Bool
    ) {}
}

extend LockResponse <: Serializable<LockResponse> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("success", success))
    }
    public static func deserialize(
        dm: DataModel
    ): LockResponse {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return LockResponse( 
            Bool.deserialize(dms.get("success"))
        )
    }
}