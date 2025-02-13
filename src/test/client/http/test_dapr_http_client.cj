package dapr_cangjie_sdk.test.client.http

import std.io.*

open class ByteArraySource <: Source {
    var pos = 0
    var closed = false
    public ByteArraySource(let byteArray: Array<UInt8>) {}

    public func read(bytes: ByteBuffer, byteCount: Int64): Int64 {
        if (pos >= this.byteArray.size) {
            return 0
        }
        let len = if (byteCount > this.byteArray.size) {
            this.byteArray.size
        } else {
            byteCount
        }
        bytes.write(byteArray.slice(pos, len))
        pos += len
        len
    }
    public func close(): Unit {
        closed = true
    }
    public func isClosed(): Bool {
        closed
    }
}
class StringSource <: ByteArraySource {
    public init(string: String) {
        super(string.toArray())
    }
}

class MockInterceptor <: Interceptor {
    public MockInterceptor(
        let response: Response,
        let requestInterceptor: (Request) -> Unit
    ) {}

    public func intercept(chain: Chain): Response {
        requestInterceptor(chain.getRequest())
        response
    }
}

class TestDaprHttpClientBuilder {
    var mockCode: Int64 = 200
    var mockBody: Option<ResponseBody> = None
    let mockHeaders = HashMap<String, Array<String>>()

    var requestInterceptor: (Request) -> Unit = { _ => }

    public func code(code: Int64) {
        mockCode = code
        this
    }

    public func ok() {
        code(200)
        this
    }

    public func json(json: String) {
        mockBody = Option.Some(ResponseBody(
            "application/json; charset=utf-8",
            json.size,
            StringSource(json)
        ))
        this
    }

    public func body(str: String) {
        mockBody = Some(ResponseBody(
            "text/plain",
            str.size,
            StringSource(str)
        ))
        this
    }

    public func body(byteArray: Array<Byte>) {
        mockBody = Some(ResponseBody(
            "application/octet-stream",
            byteArray.size,
            ByteArraySource(byteArray)
        ))
        this
    }
    
    public func header(name: String, values: Array<String>) {
        this.mockHeaders[name] = values
        this
    }

    public func request(requestInterceptor: (Request) -> Unit) {
        this.requestInterceptor = requestInterceptor
        this
    }

    public func build(): DaprClient {
        let responseBuilder = Response.builder()
            .code(mockCode)
            .body(mockBody)
        mockHeaders |> forEach { header =>
            responseBuilder.header(header[0], header[1])
        }
        let response = responseBuilder.build()
        DaprHttpClientBuilder()
            .httpClient(HttpClient.builder()
                .addInterceptor(MockInterceptor(
                    response,
                    requestInterceptor
                )).build())
            .host("mockhost")
            .port(3500)
            .build()
    }
}