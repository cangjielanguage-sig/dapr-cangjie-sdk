package dapr_cangjie_sdk.client

import std.collection.*
import dapr_cangjie_sdk.util.*
import httpclient4cj.*

public interface DaprClient {

    /**
     * Invokes a method on a remote Dapr app.
     *
     * @param appId The App ID associated with the remote app.
     * @param methodName The name of the method or url to invoke on the remote app.
     * @param request The request to pass to the method being invoked.
     * @return The response returned by the invoked method on the remote app.
     */
    func invokeMethod(
        appId: String,
        methodName: String,
        request: Request
    ): Response

    /**
     * Gets the value of a secret for a given secret store.
     * 
     * @param storeName The name of the secret store to get the secret from.
     * @param key The name of the secret to get.
     * @return Key-value pairs for the secret.
     */
    func getSecret(
        storeName: String,
        key: String
    ): Map<String, String> {
        getSecret(storeName, key, EmptyMap<String, String>())
    }

    /**
     * Gets the value of a secret for a given secret store.
     * 
     * @param storeName The name of the secret store to get the secret from.
     * @param key The name of the secret to get.
     * @param meta Optional metadata.
     * @return Key-value pairs for the secret.
     */
    func getSecret(
        storeName: String,
        key: String,
        meta: Map<String, String>
    ): Map<String, String>

    /**
     * Gets all the secrets in a secret store.
     * 
     * @param storeName The name of the secret store to get the secret from.
     * @return A map containing the secret names as fields and a map of secret keys and values as the field value.
     */
    func getBulkSecret(
        storeName: String
    ): Map<String, Map<String, String>> {
        getBulkSecret(storeName, EmptyMap<String, String>())
    }

    /**
     * Gets all the secrets in a secret store.
     * 
     * @param storeName The name of the secret store to get the secret from.
     * @param meta Optional metadata.
     * @return A map containing the secret names as fields and a map of secret keys and values as the field value.
     */
    func getBulkSecret(
        storeName: String,
        meta: Map<String, String>
    ): Map<String, Map<String, String>>

    /**
     * Perform health-check of Dapr sidecar.
     *
     * @return True if sidecar is healthy.
     */
    func checkHealth(): Bool

    /**
     * Perform health-check of Dapr sidecar's outbound APIs.
     * 
     * @return True if sidecar is healthy.
     */
    func checkOutboundHealth(): Bool

    /**
     * Calls checkOutboundHealth() until the sidecar is reporting as healthy.
     *
     * @return A function that can be called to stop waiting.
     */
    func waitForSidecar(): () -> Unit
}
