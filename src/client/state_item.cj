package dapr_cangjie_sdk.client

public enum StateConsistency {
    | Strong
    | Eventual
}

extend StateConsistency <: ToString {
    public func toString(): String {
        return match (this) {
            case Strong => "strong"
            case Eventual => "eventual"
        }
    }
}

extend StateConsistency <: Serializable<StateConsistency> {
    public func serialize(): DataModel {
        return this.toString().serialize()
    }

    public static func deserialize(dm: DataModel): StateConsistency {
        let s = if (let v: DataModelString <- dm) {
            v.getValue()
        } else {
            throw IllegalArgumentException("DataModel should be DataModelString")
        }
        return match (s) {
            case "strong" => Strong
            case "eventual" => Eventual
            case _ => throw IllegalArgumentException("unsupported consistency type '${s}'")
        }
    }
}

public enum StateConcurrency {
    | FirstWrite
    | LastWrite
}

extend StateConcurrency <: ToString {
    public func toString(): String {
        return match (this) {
            case FirstWrite => "first-write"
            case LastWrite => "last-write"
        }
    }
}

extend StateConcurrency <: Serializable<StateConcurrency> {
    public func serialize(): DataModel {
        return this.toString().serialize()
    }

    public static func deserialize(dm: DataModel): StateConcurrency {
        let s = if (let v: DataModelString <- dm) {
            v.getValue()
        } else {
            throw IllegalArgumentException("DataModel should be DataModelString")
        }
        return match (s) {
            case "first-write" => FirstWrite
            case "last-write" => LastWrite
            case _ => throw IllegalArgumentException("unsupported concurrency type '${s}'")
        }
    }
}

public class StateOptions {
    public StateOptions(
        public var concurrency: ?StateConcurrency,
        public var consistency: ?StateConsistency
    ) {}
}

extend StateOptions <: Serializable<StateOptions> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("concurrency", concurrency))
            .add(field("consistency", consistency))
    }
    public static func deserialize(
        dm: DataModel
    ): StateOptions {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return StateOptions( 
            Option<StateConcurrency>.deserialize(dms.get("concurrency")),
            Option<StateConsistency>.deserialize(dms.get("consistency"))
        )
    }
}

public class StateItem {
    public StateItem(
        public var key: String,
        public var value: DataModel,
        public var etag: ?String,
        public var metadata: ?HashMap<String, String>,
        public var options: ?StateOptions
    ) {}
}

extend StateItem <: Serializable<StateItem> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("key", key))
            .add(Field("value", value))
            .add(field("etag", etag))
            .add(field("metadata", metadata))
            .add(field("options", options))
    }
    public static func deserialize(
        dm: DataModel
    ): StateItem {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return StateItem( 
            String.deserialize(dms.get("key")),
            match (dms.get("value")) {
                // Dapr 保存状态时使用 "value" 作为值的键，
                // 然而在获取状态时，键变为了 "data"
                case null: DataModelNull => dms.get("data")
                case v => v
            },
            Option<String>.deserialize(dms.get("etag")),
            Option<HashMap<String, String>>.deserialize(dms.get("metadata")),
            Option<StateOptions>.deserialize(dms.get("options"))
        )
    }
}