package dapr_cangjie_sdk.client.http

import dapr_cangjie_sdk.client.*
import dapr_cangjie_sdk.client.exception.*
import std.collection.*
import net.http.*
import encoding.url.*

public class DaprHttpClient <: DaprClient {
    public DaprHttpClient(
        let host: String,
        let port: Int16
    ) {}

    private let httpClient: Client = ClientBuilder().build()

    public func getSecret(
        storeName: String,
        key: String,
        meta: Map<String, String>
    ): Map<String, String> {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        if (key == "") {
            throw IllegalArgumentException("empty key")
        }

        var url = "http://${host}:${port}/v1.0/secrets/${storeName}/${key}"

        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }

        if (!meta.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        println(url)

        let res = httpClient.get(url)
        match (res.status) {
            case 200 => res.readAs<HashMap<String, String>>()
            case 204 => throw DaprException(
                "Secret not found"
            )
            case 400 => throw DaprException(
                "Secret store is missing or misconfigured"
            )
            case 403 => throw DaprException(
                "Access denied"
            )
            case 500 => throw DaprException(
                "Failed to get secret or no secret stores defined"
            )
            case code => throw DaprException(
                "Failed to access Dapr server with status: ${code}"
            )
        }
    }
}
