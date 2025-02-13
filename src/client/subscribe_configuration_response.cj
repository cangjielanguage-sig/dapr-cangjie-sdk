package dapr_cangjie_sdk.client

public class SubscribeConfigurationResponse {
    public SubscribeConfigurationResponse(
        public var id: String
    ) {}
}

extend SubscribeConfigurationResponse <: Serializable<SubscribeConfigurationResponse> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("id", id))
    }
    public static func deserialize(
        dm: DataModel
    ): SubscribeConfigurationResponse {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return SubscribeConfigurationResponse( 
            String.deserialize(dms.get("id"))
        )
    }
}