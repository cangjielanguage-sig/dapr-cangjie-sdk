package dapr_cangjie_sdk.client

import stdx.net.http.ClientBuilder
import stdx.net.http.HttpRequest as StdxHttpRequest
import stdx.net.http.HttpRequestBuilder as StdxHttpRequestBuilder
import stdx.net.http.HttpHeaders as StdxHttpHeaders

public class DefaultHttpClient <: HttpClient {
    private let client = ClientBuilder().build()
    public func request(request: HttpRequest): HttpResponse {
        let requestBuilder = StdxHttpRequestBuilder()
            .method(request.method.toString())
            .url(request.url)
        request.headers |> forEach { entry =>
            entry[1] |> forEach { value =>
                requestBuilder.header(entry[0], value)
            }
        }
        if (let Some(b) <- request.body) {
            requestBuilder.body(b.data)
        }

        let res = client.send(requestBuilder.build())

        return HttpResponse(
            status: Int64(res.status),
            headers: HttpHeaders(res.headers),
            body: InputStreamHttpResponseBody(res.body)
        )
    }
}