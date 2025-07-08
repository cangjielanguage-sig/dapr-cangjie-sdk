package dapr_cangjie_sdk.client.exception

import stdx.serialization.serialization.*

public class DaprException <: Exception & Serializable<DaprException> {
    public DaprException(
        public let errorCode: String,
        public let msg: String
    ) {}

    public override prop message: String {
        get() {
            "Dapr exception: error code ${errorCode}, message: ${msg}"
        }
    }

    public func serialize(): DataModel {
        DataModelStruct()
            .add(field<String>("errorCode", errorCode))
            .add(field<String>("message", msg))
    }

    public static func deserialize(dm: DataModel): DaprException {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        DaprException(
            String.deserialize(dms.get("errorCode")),
            String.deserialize(dms.get("message"))
        )
    }
}