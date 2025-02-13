package dapr_cangjie_sdk.client

public class UnlockResponse {
    public UnlockResponse(
        public var status: UnlockResponseStatus
    ) {}
}

extend UnlockResponse <: Serializable<UnlockResponse> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("status", status))
    }
    public static func deserialize(
        dm: DataModel
    ): UnlockResponse {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return UnlockResponse( 
            UnlockResponseStatus.deserialize(dms.get("status"))
        )
    }
}

public enum UnlockResponseStatus <: Serializable<UnlockResponseStatus> {
    | Success
    | LockDoesNotExist
    | LockBelongsToOthers
    | InternalError

    public func serialize(): DataModel {
        return DataModelInt(
            match (this) {
                case Success => 0
                case LockDoesNotExist => 1
                case LockBelongsToOthers => 2
                case InternalError => 3
            }
        )
    }

    public static func deserialize(dm: DataModel): UnlockResponseStatus {
        let dmi = match (dm) {
            case dmi: DataModelInt => dmi
            case _ => throw Exception("this data is not DataModelInt")
        }
        return match (dmi.getValue()) {
            case 0 => Success
            case 1 => LockDoesNotExist
            case 2 => LockBelongsToOthers
            case 3 => InternalError
            case _ => throw Exception("invalid status code")
        }
    }

}