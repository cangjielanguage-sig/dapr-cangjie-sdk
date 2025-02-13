package dapr_cangjie_sdk.client

public class UnsubscribeConfigurationResponse {
    public UnsubscribeConfigurationResponse(
        public var ok: ?Bool,
        public var message: ?String
    ) {}
}

extend UnsubscribeConfigurationResponse <: Serializable<UnsubscribeConfigurationResponse> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("ok", ok))
            .add(field("message", message))
    }
    public static func deserialize(
        dm: DataModel
    ): UnsubscribeConfigurationResponse {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return UnsubscribeConfigurationResponse( 
            Option<Bool>.deserialize(dms.get("ok")),
            Option<String>.deserialize(dms.get("message"))
        )
    }
}

