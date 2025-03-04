package dapr_cangjie_sdk.client

public class ConfigurationItem {
    public ConfigurationItem(
        public var value: String,
        public var version: ?String
    ) {}
}

extend ConfigurationItem <: Serializable<ConfigurationItem> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("value", value))
            .add(field("version", version))
    }
    public static func deserialize(
        dm: DataModel
    ): ConfigurationItem {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return ConfigurationItem( 
            String.deserialize(dms.get("value")),
            Option<String>.deserialize(dms.get("version"))
        )
    }
}