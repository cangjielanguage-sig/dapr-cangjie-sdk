package dapr_cangjie_sdk.client

import std.collection.*
import dapr_cangjie_sdk.util.*

public interface DaprClient {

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

}
