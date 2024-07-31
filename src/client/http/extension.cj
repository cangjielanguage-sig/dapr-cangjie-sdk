package dapr_cangjie_sdk.client.http

import encoding.json.*
import serialization.serialization.*
import httpclient4cj.*

extend Response {
    public func getAs<T>(): T where T <: Serializable<T> {
        this.getBody().getOrThrow().getAs<T>()
    }
}

extend ResponseBody {
    public func getJson(): JsonValue {
        JsonValue.fromStr(this.getString())
    }
    public func getAs<T>(): T where T <: Serializable<T> {
        T.deserialize(DataModel.fromJson(this.getJson()))
    }
}