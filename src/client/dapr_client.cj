package dapr_cangjie_sdk.client

private let emptyStringMap = HashMap<String, String>()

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
        request: HttpRequest
    ): HttpResponse

    /**
     * Publishes a message to a given topic.
     *
     * @param pubsubName The name of pubsub component.
     * @param topic The name of the topic.
     */
    func publishEvent(
        pubsubName: String,
        topic: String
    ): Unit {
        return publishEvent(
            pubsubName, topic,
            emptyStringMap
        )
    }
    
    /**
     * Publishes a message to a given topic.
     *
     * @param pubsubName The name of pubsub component.
     * @param topic The name of the topic.
     * @param meta Optional metadata. This can include the following:\n
     *   ttlInSeconds - The number of seconds for the message to expire\n
     *   rawPayload - Boolean to determine if Dapr should publish the event without wrapping it as CloudEvent\n
     * @note Additional metadata parameters are available based on each pubsub component.
     */
    func publishEvent(
        pubsubName: String,
        topic: String,
        meta: Map<String, String>
    ): Unit {
        return publishEvent(
            pubsubName, topic,
            Array<Byte>(),
            "",
            meta
        )
    }

    /**
     * Publishes a message to a given topic.
     *
     * @param pubsubName The name of pubsub component.
     * @param topic The name of the topic.
     * @param data The event data, which can be a serializable object, or a cloud event.
     */
    func publishEvent(
        pubsubName: String,
        topic: String,
        data: DataModel
    ): Unit {
        return publishEvent(
            pubsubName,
            topic,
            data,
            emptyStringMap
        )
    }

    /**
     * Publishes a message to a given topic.
     *
     * @param pubsubName The name of pubsub component.
     * @param topic The name of the topic.
     * @param data The event data, which can be a serializable object, or a cloud event.
     * @param meta Optional metadata. This can include the following:\n
     *   ttlInSeconds - The number of seconds for the message to expire\n
     *   rawPayload - Boolean to determine if Dapr should publish the event without wrapping it as CloudEvent\n
     * @note Additional metadata parameters are available based on each pubsub component.
     */
    func publishEvent(
        pubsubName: String,
        topic: String,
        data: DataModel,
        meta: Map<String, String>
    ): Unit {
        return publishEvent(
            pubsubName, topic,
            data.toJson().toJsonString().toArray(),
            if (isCloudEvent(data)) {
                "application/cloudevents+json"
            } else if (data is DataModelStruct) {
                "application/json"
            } else {
                ""
            },
            meta
        )
    }

    /**
     * Publishes a message to a given topic.
     *
     * @param pubsubName The name of pubsub component.
     * @param topic The name of the topic.
     * @param data The event data, which can be a string, a serialized object, or a cloud event.
     * @param dataContentType The MIME type of the data.
     * @param meta Optional metadata. This can include the following:\n
     *   ttlInSeconds - The number of seconds for the message to expire\n
     *   rawPayload - Boolean to determine if Dapr should publish the event without wrapping it as CloudEvent\n
     * @note Additional metadata parameters are available based on each pubsub component.
     */
    func publishEvent(
        pubsubName: String,
        topic: String,
        data: Array<Byte>,
        dataContentType: String,
        meta: Map<String, String>
    ): Unit

    /**
     * Publishes multiple messages to a given topic.
     *
     * @param pubsubName The name of pubsub component.
     * @param topic The name of the topic.
     * @param data The event data, which can be an array of strings, serialized objects, or cloud events.
     * @return A BulkPublishResponse containing information about failed entries.
     */
    func bulkPublishEvent(
        pubsubName: String,
        topic: String,
        data: Array<DataModel>
    ): BulkPublishResponse {
        return bulkPublishEvent(
            pubsubName,
            topic,
            data,
            emptyStringMap
        )
    }

    /**
     * Publishes multiple messages to a given topic.
     *
     * @param pubsubName The name of pubsub component.
     * @param topic The name of the topic.
     * @param data The event data, which can be an array of strings, serialized objects, or cloud events.
     * @param meta Optional metadata. This can include the following:\n
     *   rawPayload - Boolean to determine if Dapr should publish the event without wrapping it as CloudEvent\n
     *   maxBulkPubBytes - Maximum bytes to publish in a bulk publish request\n
     * @return A BulkPublishResponse containing information about failed entries.
     */
    func bulkPublishEvent(
        pubsubName: String,
        topic: String,
        data: Array<DataModel>,
        meta: Map<String, String>
    ): BulkPublishResponse

    /**
     * Saves an array of state objects.
     *
     * @param storeName The name of the state store.
     * @param states The states to be saved.
     * @param meta Optional metadata. This can include the following:\n
     *   ttlInSeconds - The number of seconds for the message to expire.
     */
    func saveState(
        storeName: String,
        states: Array<StateItem>,
        meta: Map<String, String>
    ): Unit

    /**
     * Saves an array of state objects.
     *
     * @param storeName The name of the state store.
     * @param states The states to be saved.
     */
    func saveState(
        storeName: String,
        states: Array<StateItem>
    ): Unit {
        saveState(storeName, states, emptyStringMap)
    }

    /**
     * Get the state for a specific key.
     *
     * @param storeName The name of the state store.
     * @param key The key of the desired state.
     * @param consistency Read consistency mode.
     * @param meta Optional metadata.
     * @return The state.
     */
    func getState(
        storeName: String,
        key: String,
        consistency: ?StateConsistency,
        meta: Map<String, String>
    ): StateItem

    /**
     * Get the state for a specific key.
     *
     * @param storeName The name of the state store.
     * @param key The key of the desired state.
     * @param meta Optional metadata.
     * @return The state.
     */
    func getState(
        storeName: String,
        key: String
    ): StateItem {
        return getState(
            storeName,
            key,
            None,
            emptyStringMap
        )
    }

    /**
     * Get a list of states for a given list of keys.
     *
     * @param storeName The name of the state store.
     * @param keys The list of keys to get values for.
     * @param parallelism The number of concurrent get operations the Dapr runtime will issue to the state store. a value equal to or smaller than 0 means max parallelism.
     * @param meta Optional metadata.
     * @return The list of states. If a state is not found, the corresponding StateItem value will be set to DataModelNull.
     */
    func getBulkState(
        storeName: String,
        keys: Array<String>,
        parallelism: Int,
        meta: Map<String, String>
    ): Array<StateItem>

    /**
     * Get a list of states for a given list of keys.
     *
     * @param storeName The name of the state store.
     * @param keys The list of keys to get values for.
     * @param parallelism The number of concurrent get operations the Dapr runtime will issue to the state store. a value equal to or smaller than 0 means max parallelism.
     * @return The list of states. If a state is not found, the corresponding StateItem value will be set to DataModelNull.
     */
    func getBulkState(
        storeName: String,
        keys: Array<String>,
        parallelism: Int
    ): Array<StateItem> {
        return getBulkState(
            storeName,
            keys,
            parallelism,
            emptyStringMap
        )
    }
    
    /**
     * Delete the state for a specific key.
     *
     * @param storeName The name of the state store.
     * @param key The key of the state.
     * @param options Delete options.
     * @param etag ETag associated with the key to be deleted.
     * @param meta Optional metadata.
     */
    func deleteState(
        storeName: String,
        key: String,
        options: ?StateOptions,
        etag: ?String,
        meta: Map<String, String>
    ): Unit

    /**
     * Delete the state for a specific key.
     *
     * @param storeName The name of the state store.
     * @param key The key of the state.
     * @param options Delete options.
     * @param etag ETag associated with the key to be deleted.
     */
    func deleteState(
        storeName: String,
        key: String,
        options: ?StateOptions,
        etag: ?String
    ): Unit {
        deleteState(
            storeName,
            key,
            options,
            etag,
            emptyStringMap
        )
    }

    /**
     * Delete the state for a specific key.
     *
     * @param storeName The name of the state store.
     * @param key The key of the state.
     */
    func deleteState(
        storeName: String,
        key: String
    ): Unit {
        deleteState(storeName, key, None, None)
    }

    /**
     * Query the key/value state.
     * 
     * @param storeName The name of the state store.
     * @param request The query request.
     * @param meta Optional metadata.
     * @return An array of objects along with a token
     */
    func queryState(
        storeName: String,
        request: QueryStateRequest,
        meta: Map<String, String>
    ): QueryStateResponse

    /**
     * Query the key/value state.
     * 
     * @param storeName The name of the state store.
     * @param request The query request.
     * @return An array of objects along with a token
     */
    func queryState(
        storeName: String,
        request: QueryStateRequest
    ): QueryStateResponse {
        return queryState(storeName, request, emptyStringMap)
    }

    /**
     * Execute state transaction.
     *
     * @param storeName The name of the state store.
     * @param request The state transaction request.
     */
    func execStateTransaction(
        storeName: String,
        request: StateTransactionRequest
    ): Unit

    /**
     * Execute state transaction.
     *
     * @param storeName The name of the state store.
     * @param operations An array of state operation.
     * @param meta The metadata for the transaction that applies to all operations.
     */
    func execStateTransaction(
        storeName: String,
        operations: Array<StateOperation>,
        meta: HashMap<String, String>
    ): Unit {
        execStateTransaction(
            storeName,
            StateTransactionRequest(
                operations,
                meta
            )
        )
    }

    /**
     * Execute state transaction.
     *
     * @param storeName The name of the state store.
     * @param operations An array of state operation.
     */
    func execStateTransaction(
        storeName: String,
        operations: Array<StateOperation>
    ): Unit {
        execStateTransaction(
            storeName,
            StateTransactionRequest(
                operations,
                None
            )
        )
    }

    /**
     * Invokes a Dapr output binding.
     *
     * @param bindingName The name of the binding store.
     * @param operation Dapr bindings support various operations, such as `create`. See the [different specs](https://docs.dapr.io/reference/components-reference/supported-bindings/) on each binding to see the list of supported operations.
     * @param data The payload to be sent to the output binding.
     * @return Response
     */
    func invokeBinding(
        bindingName: String,
        operation: String,
        data: DataModel
    ): HttpResponse {
        return invokeBinding(
            bindingName,
            operation,
            data,
            emptyStringMap
        )
    }

    /**
     * Invokes a Dapr output binding.
     *
     * @param bindingName The name of the binding store.
     * @param operation Dapr bindings support various operations, such as `create`. See the [different specs](https://docs.dapr.io/reference/components-reference/supported-bindings/) on each binding to see the list of supported operations.
     * @param data The payload to be sent to the output binding.
     * @param meta Optional metadata.
     * @return Response
     */
    func invokeBinding(
        bindingName: String,
        operation: String,
        data: DataModel,
        meta: Map<String, String>
    ): HttpResponse

    /**
     * Invokes an actor method through Dapr.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param method The name of the method to invoke.
     * @return The response returned by the invoked actor on the remote app.
     */
    func invokeActor(
        actorType: String,
        actorId: String,
        method: String
    ): DataModel {
        return invokeActor(actorType, actorId, method, None)
    }

    /**
     * Invokes an actor method through Dapr.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param method The name of the method to invoke.
     * @param param The param to pass to the actor being invoked.
     * @return The response returned by the invoked actor on the remote app.
     */
    func invokeActor(
        actorType: String,
        actorId: String,
        method: String,
        param: ?DataModel
    ): DataModel

    /**
     * Persists the change to the state for an actor as a multi-item transaction.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param operations With the ActorStateTTL feature enabled, actor clients can set the `ttlInSeconds` field in the transaction metadata to have the state expire after that many seconds. If the `ttlInSeconds` field is not set, the state will not expire.
     */
    func saveActorStateTransactionally(
        actorType: String,
        actorId: String,
        operations: Array<ActorStateOperation>
    ): Unit

    /**
     * Gets the state for an actor using a specified key.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param key The key for the state value.
     * @return The state value.
     */
    func getActorState(
        actorType: String,
        actorId: String,
        key: String
    ): ?DataModel

    /**
     * Creates a persistent reminder for an actor.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param name The name of the reminder to create.
     * @param reminder The reminder to create.
     */
    func registerActorReminder(
        actorType: String,
        actorId: String,
        name: String,
        reminder: ActorReminder
    ): Unit

    /**
     * Gets a reminder for an actor.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param name The name of the reminder to get.
     * @return The reminder.
     */
    func getActorReminder(
        actorType: String,
        actorId: String,
        name: String
    ): ?ActorReminder

    /**
     * Deletes a reminder for an actor.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param name The name of the reminder to delete.
     */
    func unregisterActorReminder(
        actorType: String,
        actorId: String,
        name: String
    ): Unit

    /**
     * Creates a timer for an actor.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param name The name of the timer to create.
     * @param timer The timer to create.
     */
    func registerActorTimer(
        actorType: String,
        actorId: String,
        name: String,
        timer: ActorTimer
    ): Unit

    /**
     * Deletes a timer for an actor.
     *
     * @param actorType The actor type.
     * @param actorId The actor ID.
     * @param name The name of the timer to delete.
     */
    func unregisterActorTimer(
        actorType: String,
        actorId: String,
        name: String
    ): Unit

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
        return getSecret(storeName, key, emptyStringMap)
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
        return getBulkSecret(storeName, emptyStringMap)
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
     * Gets all configuration items from a store.
     *
     * @param storeName The name of the configuration store, which can be found in the metadata.name field in the component file.
     * @return A map containing all configuration items.
     */
    func getConfiguration(
        storeName: String
    ): Map<String, ConfigurationItem> {
        return getConfiguration(storeName, [])
    }

    /**
     * Gets configuration items from a store.
     *
     * @param storeName The name of the configuration store, which can be found in the metadata.name field in the component file.
     * @param keys Specifies the keys to retrieve.
     * @return A map containing configuration items.
     */
    func getConfiguration(
        storeName: String,
        keys: Iterable<String>
    ): Map<String, ConfigurationItem>

    /**
     * Subscribes all configuration items from a store.
     *
     * @param storeName The name of the configuration store, which can be found in the metadata.name field in the component file.
     * @return The returned id parameter can be used to unsubscribe to the specific set of keys provided on the subscribe API call. This should be retained by the application.
     */
    func subscribeConfiguration(
        storeName: String
    ): String {
        return subscribeConfiguration(storeName, [])
    }

    /**
     * Subscribes configuration items from a store.
     *
     * @param storeName The name of the configuration store, which can be found in the metadata.name field in the component file.
     * @param keys Specifies the keys to subscribe.
     * @return The returned id parameter can be used to unsubscribe to the specific set of keys provided on the subscribe API call. This should be retained by the application.
     */
    func subscribeConfiguration(
        storeName: String,
        keys: Iterable<String>
    ): String

    /**
     * Unsubscribes configuration
     *
     * @param storeName The name of the configuration store, which can be found in the metadata.name field in the component file.
     * @param subscriptionId The value returned from the subscribe API.
     */
    func unsubscribeConfiguration(
        storeName: String,
        subscriptionId: String
    ): Unit

    /**
     * Acquires a lock by supplying a named lock owner and the resource ID to lock
     *
     * @param storeName The name of the lock store, which can be found in the metadata.name field in the component file.
     * @param resourceId The ID of the resource to lock.
     * @param lockOwner The name of the lock owner. Should be set to a unique value per-request.
     * @param expiryInSeconds The time in seconds to hold the lock before it expires.
     * @return True if the locking is successful.
     */
    func lock(
        storeName: String,
        resourceId: String,
        lockOwner: String,
        expiryInSeconds: Int
    ): Bool

    /**
     * Unlocks an existing lock based on the lock owner and resource id
     * 
     * @param storeName The name of the lock store, which can be found in the metadata.name field in the component file.
     * @param resourceId The ID of the resource to lock.
     * @param lockOwner The name of the lock owner. Should be set to a unique value per-request.
     * @return Unlock result.
     */
    func unlock(
        storeName: String,
        resourceId: String,
        lockOwner: String
    ): UnlockResponseStatus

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

    /**
     * Gets the Dapr sidecar information.
     * 
     * @return The Dapr sidecar information.
     */
    func getMetadata(): GetMetadataResponse

    /**
     * Add a custom label to the Dapr sidecar information.
     * 
     * @param attributeName Custom attribute name.
     * @param attributeValue Custom attribute value.
     */
    func setMetadata(attributeName: String, attributeValue: String): Unit


    /**
     * Encrypts a value provided as a byte array using a specified key and crypto component.
     *
     * @param storeName The name of the configuration store, which can be found in the metadata.name field in the component file.
     * @param stream The data to be encrypted.
     * @param keyName The name of the key to use for the encryption operation.
     * @param encryptOptions Options for encryption.
     * @return The encrypted data.
     */
    func encrypt(
        storeName: String,
        stream: InputStream,
        keyName: String,
        encryptOptions: EncryptOptions
    ): InputStream

    /**
     * Decrypts a value provided as a byte array using a specified key and crypto component.
     * 
     * @param storeName The name of the configuration store, which can be found in the metadata.name field in the component file.
     * @param stream The data to be decrypted.
     * @param keyName The name of the key to use for the decryption operation.
     * @return The decrypted data.
     */
    func decrypt(
        storeName: String,
        stream: InputStream,
        keyName: String
    ): InputStream


    /**
     * Schedules a job with a name.
     *
     * @param job The job to be created.
     */
    func scheduleJob(
        job: Job
    ): Unit

    /**
     * Gets a job from its name.
     *
     * @param name The name of the job.
     * @return Job data.
     */
    func getJob(
        name: String
    ): Job

    /**
     * Deletes a named job.
     *
     * @param name The name of the job.
     */
    func deleteJob(
        name: String
    ): Unit
}
