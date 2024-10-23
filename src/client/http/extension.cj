package dapr_cangjie_sdk.client.http

extend Response {
    public func getAs<T>(): T where T <: Serializable<T> {
        return this.getBody().getOrThrow().getAs<T>()
    }
}

extend ResponseBody {
    public func getJson(): JsonValue {
        return JsonValue.fromStr(this.getString())
    }
    public func getAs<T>(): T where T <: Serializable<T> {
        return T.deserialize(DataModel.fromJson(this.getJson()))
    }
}

public func toInputStream(source: Source): InputStream {
    let result = ByteArrayStream()
    try (r = source) {
        while (source.read(result, 4096) > 0) {}
    } catch (e: EOFException) {}
    return result
}