package dapr_cangjie_sdk.client

public class HttpResponse {
    public HttpResponse(
        public var status!: Int,
        public var headers!: HttpHeaders,
        public var body!: HttpResponseBody
    ) {}
}

public interface HttpResponseBody {
    prop repeatable: Bool
    prop size: Option<Int64>
    func asInputStream(): InputStream
    func asString(): String {
        return String.fromUtf8(asBytes())
    }
    func asBytes(): Array<Byte> {
        let buffer = ByteBuffer()
        copy(asInputStream(), to: buffer)
        return buffer.bytes()
    }
    func asJsonDataModel(): DataModel {
        return asString() |> JsonValue.fromStr |> DataModel.fromJson
    }
    func asJson<T>(): T where T <: Serializable<T> {
        return asJsonDataModel() |> T.deserialize
    }
}

public class InputStreamHttpResponseBody <: HttpResponseBody {
    public InputStreamHttpResponseBody(
        private let stream: InputStream,
        private let bodySize: Option<Int64>
    ) {}
    public init(stream: InputStream) {
        this.stream = stream
        this.bodySize = None
    }

    public prop repeatable: Bool {
        get() {
            false
        }
    }
    public prop size: Option<Int64> {
        get() {
            bodySize
        }
    }
    public func asInputStream(): InputStream {
        return stream
    }
}

public class BytesHttpResponseBody <: HttpResponseBody {
    public BytesHttpResponseBody(
        private let data: Array<Byte>
    ) {}

    public prop repeatable: Bool {
        get() {
            true
        }
    }
    public prop size: Option<Int64> {
        get() {
            data.size
        }
    }
    public func asInputStream(): InputStream {
        return ByteBuffer(data)
    }
}