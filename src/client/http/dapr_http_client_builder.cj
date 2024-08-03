package dapr_cangjie_sdk.client.http

import dapr_cangjie_sdk.client.DaprClient
import httpclient4cj.*

public class DaprHttpClientBuilder {
    var apiHost: String = "localhost"
    var apiPort: Int32 = 3500
    var client: HttpClient = HttpClient.builder().build()

    public func host(host: String) {
        apiHost = host
        this
    }

    public func port(port: Int32) {
        apiPort = port
        this
    }

    public func httpClient(httpClient: HttpClient) {
        client = httpClient
        this
    }

    public func build(): DaprClient {
        DaprHttpClient(apiHost, apiPort, client)
    }
}