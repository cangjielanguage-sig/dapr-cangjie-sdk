package dapr_cangjie_sdk.client.http

import dapr_cangjie_sdk.client.*
import dapr_cangjie_sdk.client.exception.*
import std.collection.*
import encoding.url.*
import httpclient4cj.*

public class DaprHttpClient <: DaprClient {
    public DaprHttpClient(
        let host: String,
        let port: Int32,
        let httpClient: HttpClient
    ) {}

    public func invokeMethod(
        appId: String,
        methodName: String,
        request: Request
    ): Response {
        if (appId == "") {
            throw IllegalArgumentException("empty appId")
        }
        if (methodName == "") {
            throw IllegalArgumentException("empty methodName")
        }
        let url = request.getUrl().replace(
            scheme: "http",
            hostName: host,
            port: port.toString(),
            path: "/v1.0/invoke/${appId}/method/${methodName}"
        )
        httpClient.newCall(
            request.newBuilder().url(url)
                .build()
        ).execute()
    }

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

        let res = httpClient.newCall(
            Request.builder().url(url).get().build()
        ).execute()
        match (res.getCode()) {
            case 200 => res.getAs<HashMap<String, String>>()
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

    public func getBulkSecret(
        storeName: String,
        meta: Map<String, String>
    ): Map<String, Map<String, String>> {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        var url = "http://${host}:${port}/v1.0/secrets/${storeName}/bulk"

        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }

        if (!meta.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let res = httpClient.newCall(
            Request.builder().url(url).get().build()
        ).execute()
        match (res.getCode()) {
            case 200 =>
                res.getAs<HashMap<
                    String, HashMap<String, String>
                >>() |> map { entry =>
                    (entry as (String, Map<String, String>)).getOrThrow()
                } |> collectHashMap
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
