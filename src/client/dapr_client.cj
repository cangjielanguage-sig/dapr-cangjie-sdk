package dapr_cangjie_sdk.client

import std.collection.*
import dapr_cangjie_sdk.util.*
import httpclient4cj.*

public interface DaprClient {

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

}
