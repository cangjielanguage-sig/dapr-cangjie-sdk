package dapr_cangjie_sdk.client

import ginger.*

public class GingerHttpClient <: HttpClient {
    private let ginger = Ginger()
    public func request(request: HttpRequest): HttpResponse {
        let gingerResponse = ginger.request(
            config: RequestConfig(
                headers: request.headers |> map { entry =>
                    (entry[0], entry[1])
                },
                method: request.method.toString(),
                url: request.url.toString(),
            ),
            body: if (let Some(b) <- request.body) {
                RequestBody.of(b.data)
            } else {
                None
            }
        )
        return HttpResponse(
            status: Int64(gingerResponse.status),
            headers: HttpHeaders(gingerResponse.headers),
            body: InputStreamHttpResponseBody(gingerResponse.body)
        )
    }
}