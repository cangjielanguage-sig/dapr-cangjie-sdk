package dapr_cangjie_sdk.test.client.http

import dapr_cangjie_sdk.client.DaprClient
import dapr_cangjie_sdk.client.http.*
import httpclient4cj.*
import std.io.*

class StringSource <: Source {
    var pos = 0
    var closed = false
    let string: Array<UInt8>
    public init(string: String) {
        this.string = string.toArray()
    }

    public func read(bytes: ByteArrayStream, byteCount: Int64): Int64 {
        if (pos >= this.string.size) {
            return 0
        }
        let len = if (byteCount > this.string.size) {
            this.string.size
        } else {
            byteCount
        }
        bytes.write(string.slice(pos, len))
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

    public func request(requestInterceptor: (Request) -> Unit) {
        this.requestInterceptor = requestInterceptor
        this
    }

    public func build(): DaprClient {
        DaprHttpClientBuilder()
            .httpClient(HttpClient.builder()
                .addInterceptor(MockInterceptor(
                    Response.builder()
                        .code(mockCode)
                        .body(mockBody)
                        .build(),
                    requestInterceptor
                )).build())
            .host("mockhost")
            .port(3500)
            .build()
    }
}