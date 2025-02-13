package dapr_cangjie_sdk.client

public class QueryStateRequest {
    public QueryStateRequest(
        public var filter: ?QueryStateFilter,
        public var sort: ?Array<QueryStateSort>,
        public var page: ?QueryStatePage
    ) {}
}

extend QueryStateRequest <: Serializable<QueryStateRequest> {
    public func serialize(): DataModel {
        let r = DataModelStruct()
        ifSome(filter) { v => r.add(field("filter", v)) }
        ifSome(sort) { v => r.add(field("sort", v)) }
        ifSome(page) { v => r.add(field("page", v)) }
        return r
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStateRequest {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return QueryStateRequest( 
            Option<QueryStateFilter>.deserialize(dms.get("filter")),
            Option<Array<QueryStateSort>>.deserialize(dms.get("sort")),
            Option<QueryStatePage>.deserialize(dms.get("page"))
        )
    }
}

public enum QueryStateFilter {
    | EQ(String, String)
    | NEQ(String, String)
    | GT(String, String)
    | GTE(String, String)
    | LT(String, String)
    | LTE(String, String)
    | IN(String, Array<String>)
    | AND(Array<QueryStateFilter>)
    | OR(Array<QueryStateFilter>)
}

extend QueryStateFilter <: Serializable<QueryStateFilter> {
    public func serialize(): DataModel {
        return match (this) {
            case EQ(k, v) => DataModelStruct()
                .add(Field("EQ", DataModelStruct()
                    .add(field(k, v))
                ))
            case NEQ(k, v) => DataModelStruct()
                .add(Field("NEQ", DataModelStruct()
                    .add(field(k, v))
                ))
            case GT(k, v) => DataModelStruct()
                .add(Field("GT", DataModelStruct()
                    .add(field(k, v))
                ))
            case GTE(k, v) => DataModelStruct()
                .add(Field("GTE", DataModelStruct()
                    .add(field(k, v))
                ))
            case LT(k, v) => DataModelStruct()
                .add(Field("LT", DataModelStruct()
                    .add(field(k, v))
                ))
            case LTE(k, v) => DataModelStruct()
                .add(Field("LTE", DataModelStruct()
                    .add(field(k, v))
                ))
            case IN(k, f) => DataModelStruct()
                .add(Field("IN", DataModelStruct()
                    .add(field(k, f))
                ))
            case AND(f) => DataModelStruct()
                .add(field("AND", f))
            case OR(f) => DataModelStruct()
                .add(field("OR", f))
        }
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStateFilter {
        throw UnsupportedException()
    }
}

public class QueryStateSort {
    /**
     * QueryStateSort
     * 
     * @param key The key in the state store.
     * @param order The sorting order. If omitted, ascending order is the default.
     */
    public QueryStateSort(
        public var key: String,
        public var order: ?QueryStateOrder
    ) {}
}

extend QueryStateSort <: Serializable<QueryStateSort> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("key", key))
            .add(field("order", order))
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStateSort {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return QueryStateSort( 
            String.deserialize(dms.get("key")),
            Option<QueryStateOrder>.deserialize(dms.get("order"))
        )
    }
}

public enum QueryStateOrder {
    | ASC
    | DESC
}

extend QueryStateOrder <: Serializable<QueryStateOrder> {
    public func serialize(): DataModel {
        return DataModelString(match (this) {
            case ASC => "ASC"
            case DESC => "DESC"
        })
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStateOrder {
        let dms = match(dm) {
            case d: DataModelString => d
            case _ => throw Exception("this data is not DataModelString")
        }
        return match (dms.getValue()) {
            case "ASC" => ASC
            case "DESC" => DESC
            case unknown => throw Exception("unknown order '${unknown}'")
        }
    }   
}

public class QueryStatePage {
    /**
     * QueryStatePage
     *
     * @param limit The page size.
     * @param token An iteration token returned by the component, used in subsequent queries
     */
    public QueryStatePage(
        public var limit: ?Int,
        public var token: ?String
    ) {}
}

extend QueryStatePage <: Serializable<QueryStatePage> {
    public func serialize(): DataModel {
        let r = DataModelStruct()
        ifSome(limit) { v => r.add(field("limit", v)) }
        ifSome(token) { v => r.add(field("token", v)) }
        return r
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStatePage {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return QueryStatePage( 
            Option<Int>.deserialize(dms.get("limit")),
            Option<String>.deserialize(dms.get("token"))
        )
    }
}