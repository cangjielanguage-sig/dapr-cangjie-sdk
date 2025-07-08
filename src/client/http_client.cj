package dapr_cangjie_sdk.client

public interface HttpClient {
    func request(request: HttpRequest): HttpResponse
}