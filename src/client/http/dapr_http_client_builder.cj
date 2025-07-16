package dapr_cangjie_sdk.client.http


public class DaprHttpClientBuilder {
    var apiHost: String = "localhost"
    var apiPort: Int32 = 3500
    var client: HttpClient = DefaultHttpClient()

    public func host(host: String) {
        apiHost = host
        return this
    }

    public func port(port: Int32) {
        apiPort = port
        return this
    }

    public func httpClient(httpClient: HttpClient) {
        client = httpClient
        return this
    }

    public func build(): DaprClient {
        return DaprHttpClient(apiHost, apiPort, client)
    }
}