package dapr_cangjie_sdk.client.http

extend Response {
    public func getAsDataModel(): DataModel {
        return this.getBody().getOrThrow().getAsDataModel()
    }
    public func getAs<T>(): T where T <: Serializable<T> {
        return this.getBody().getOrThrow().getAs<T>()
    }
}

extend ResponseBody {
    public func getJson(): JsonValue {
        return JsonValue.fromStr(this.getString())
    }
    public func getAsDataModel(): DataModel {
        return DataModel.fromJson(this.getJson())
    }
    public func getAs<T>(): T where T <: Serializable<T> {
        return T.deserialize(this.getAsDataModel())
    }
}

public func toInputStream(source: Source): InputStream {
    let result = ByteBuffer()
    try (r = source) {
        while (source.read(result, 4096) > 0) {}
    } catch (e: EOFException) {}
    return result
}