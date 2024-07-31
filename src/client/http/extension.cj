package dapr_cangjie_sdk.client.http

import std.io.*
import net.http.*
import encoding.json.*
import serialization.serialization.*
import std.collection.*

extend HttpResponse {
    public func readText(): String {
        StringReader(this.body).readToEnd()
    }
    public func readJson(): JsonValue {
        JsonValue.fromStr(this.readText())
    }
    public func readAs<T>(): T where T <: Serializable<T> {
        T.deserialize(DataModel.fromJson(this.readJson()))
    }
}
