package dapr_cangjie_sdk.test.client.http

import std.io.*

class MockHttpClient <: HttpClient {
    MockHttpClient(
        private let interceptor: (HttpRequest) -> Unit,
        private let response: HttpResponse
    ) {}

    public func request(req: HttpRequest): HttpResponse {
        interceptor(req)
        return response
    }
}

class TestDaprHttpClientBuilder {
    var mockCode: Int64 = 200
    var mockBody: HttpResponseBody = BytesHttpResponseBody([])
    let mockHeaders = HttpHeaders()

    var requestInterceptor: (HttpRequest) -> Unit = { _ => }

    public func code(code: Int64) {
        mockCode = code
        this
    }

    public func ok() {
        code(200)
        this
    }

    public func json(json: String) {
        mockHeaders.add("Content-Type", ["application/json"])
        mockBody = BytesHttpResponseBody(json.toArray())
        this
    }

    public func body(str: String) {
        mockHeaders.add("Content-Type", ["plain/text"])
        mockBody = BytesHttpResponseBody(str.toArray())
        this
    }

    public func body(byteArray: Array<Byte>) {
        mockHeaders.add("Content-Type", ["application/octet-stream"])
        mockBody = BytesHttpResponseBody(byteArray)
        this
    }
    
    public func header(name: String, values: Array<String>) {
        mockHeaders.add(name, values)
        this
    }

    public func request(requestInterceptor: (HttpRequest) -> Unit) {
        this.requestInterceptor = requestInterceptor
        this
    }

    public func build(): DaprClient {
        let res = HttpResponse(
            status: mockCode,
            headers: mockHeaders,
            body: mockBody
        )
        return DaprHttpClientBuilder()
            .httpClient(MockHttpClient(requestInterceptor, res))
            .host("mockhost")
            .port(3500)
            .build()
    }
}