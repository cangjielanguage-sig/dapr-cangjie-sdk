package dapr_cangjie_sdk.client

public class QueryStateResponse {
    public QueryStateResponse(
        public var results: Array<QueryStateResult>,
        public var token: String
    ) {}
}

extend QueryStateResponse <: Serializable<QueryStateResponse> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("results", results))
            .add(field("token", token))
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStateResponse {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return QueryStateResponse( 
            Array<QueryStateResult>.deserialize(dms.get("results")),
            String.deserialize(dms.get("token"))
        )
    }
}

public class QueryStateResult {
    public QueryStateResult(
        public var key: String,
        public var data: DataModel,
        public var etag: String
    ) {}
}

extend QueryStateResult <: Serializable<QueryStateResult> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("key", key))
            .add(Field("data", data))
            .add(field("etag", etag))
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStateResult {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return QueryStateResult( 
            String.deserialize(dms.get("key")),
            dms.get("data"),
            String.deserialize(dms.get("etag"))
        )
    }
}