package dapr_cangjie_sdk.client.http

import std.sync.*
import std.time.*

public class DaprHttpClient <: DaprClient {
    public DaprHttpClient(
        let host: String,
        let port: Int32,
        let httpClient: HttpClient
    ) {}

    public func invokeMethod(
        appId: String,
        methodName: String,
        request: HttpRequest
    ): HttpResponse {
        if (appId == "") {
            throw IllegalArgumentException("empty appId")
        }
        if (methodName == "") {
            throw IllegalArgumentException("empty methodName")
        }
        request.url = request.url.replace().replace(
            scheme: "http",
            hostName: host,
            port: port.toString(),
            path: "/v1.0/invoke/${appId}/method/${methodName}"
        )

        return httpClient.request(request)
    }
    
    public func publishEvent(
        pubsubName: String,
        topic: String,
        data: Array<UInt8>,
        dataContentType: String,
        meta: Map<String, String>
    ): Unit {
        if (pubsubName == "") {
            throw IllegalArgumentException("empty pubsubName")
        }
        if (topic == "") {
            throw IllegalArgumentException("empty topic")
        }

        var url = "http://${host}:${port}/v1.0/publish/${pubsubName}/${topic}"
        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }

        if (!meta.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", [dataContentType])]),
            body: HttpRequestBody(data)
        ))

        match (res.status) {
            case 204 => return
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func bulkPublishEvent(
        pubsubName: String,
        topic: String,
        data: Array<DataModel>,
        meta: Map<String, String>
    ): BulkPublishResponse {
        if (pubsubName == "") {
            throw IllegalArgumentException("empty pubsubName")
        }
        if (topic == "") {
            throw IllegalArgumentException("empty topic")
        }

        var url = "http://${host}:${port}/v1.0-alpha1/publish/bulk/${pubsubName}/${topic}"
        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }

        if (!meta.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let request = ArrayList<BulkPublishRequest>()
        for (i in 0..data.size) {
            request.add(BulkPublishRequest(
                "${i}",
                data[i],
                if (isCloudEvent(data[i])) {
                    "application/cloudevents+json"
                } else if (data[i] is DataModelStruct) {
                    "application/json"
                } else if (data[i] is DataModelString) {
                    "text/plain"
                } else {
                    throw IllegalArgumentException("the type of event at position ${i} is not supported.")
                }
            ))
        }

        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body: HttpRequestBody.fromJson(request)
        ))
        return match (res.status) {
            case 204 => BulkPublishResponse([])
            case 500 => res.body.asJson<BulkPublishResponse>()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func saveState(
        storeName: String,
        states: Array<StateItem>,
        meta: Map<String, String>
    ): Unit {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        
        var url = "http://${host}:${port}/v1.0/state/${storeName}"
        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }
        // supports json only
        query.add("metadata.contentType", "application/json")

        if (!query.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body: HttpRequestBody.fromJson(states)
        ))
        return match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func getState(
        storeName: String,
        key: String,
        consistency: ?StateConsistency,
        meta: Map<String, String>
    ): StateItem {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        if (key == "") {
            throw IllegalArgumentException("empty key")
        }

        var url = "http://${host}:${port}/v1.0/state/${storeName}/${key}"
        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }
        if (let Some(v) <- consistency) {
            query.add("consistency", v.toString())
        }

        if (!query.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url),
        ))
        let value = match (res.status) {
            case 200 => res.body.asJsonDataModel()
            case 204 => DataModelNull()
            case _ => throw res.body.asJson<DaprException>()
        }
        let etag = res.headers.getFirst("Etag")
        return StateItem(key, value, etag, None, None)
    }

    public func getBulkState(
        storeName: String,
        keys: Array<String>,
        parallelism: Int,
        meta: Map<String, String>
    ): Array<StateItem> {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }

        var url = "http://${host}:${port}/v1.0/state/${storeName}/bulk"
        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }

        if (!meta.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let request = GetBulkStateRequest(keys, parallelism)

        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body: HttpRequestBody.fromJson(request)
        ))
        return match (res.status) {
            case 200 => res.body.asJson<Array<StateItem>>()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func deleteState(
        storeName: String,
        key: String,
        options: ?StateOptions,
        etag: ?String,
        meta: Map<String, String>
    ): Unit {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        if (key == "") {
            throw IllegalArgumentException("empty key")
        }

        var url = "http://${host}:${port}/v1.0/state/${storeName}/${key}"
        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }
        if (let Some(opt) <- options) {
            if (let Some(v) <- opt.consistency) {
                query.add("consistency", v.toString())
            }
            if (let Some(v) <- opt.concurrency) {
                query.add("concurrency", v.toString())
            }
        }

        if (!query.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let req = HttpRequest(
            method: HttpMethod.Delete,
            url: URL.parse(url),
        )
        if (let Some(v) <- etag) {
            req.headers.add("If-Match", v)
        }
        let res = httpClient.request(req)
        match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func queryState(
        storeName: String,
        request: QueryStateRequest,
        meta: Map<String, String>
    ): QueryStateResponse {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        
        var url = "http://${host}:${port}/v1.0-alpha1/state/${storeName}/query"
        let query = Form()
        for ((k, v) in meta) {
            query.add("metadata.${k}", v)
        }

        if (!query.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body: HttpRequestBody.fromJson(request)
        ))
        return match (res.status) {
            case 200 => res.body.asJson<QueryStateResponse>()
            case _ => throw res.body.asJson<DaprException>()
        }       
    }

    public func execStateTransaction(
        storeName: String,
        request: StateTransactionRequest
    ): Unit {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }

        var url = "http://${host}:${port}/v1.0/state/${storeName}/transaction"

        let req = HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body: HttpRequestBody.fromJson(request)
        )
        let res = httpClient.request(req)
        match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }       
    }

    public func invokeBinding(
        bindingName: String,
        operation: String,
        data: DataModel,
        meta: Map<String, String>
    ): HttpResponse {
        if (bindingName == "") {
            throw IllegalArgumentException("empty bindingName")
        }
        if (operation == "") {
            throw IllegalArgumentException("empty operation")
        }
        let url = "http://${host}:${port}/v1.0/bindings/${bindingName}"
        let request = InvokeBindingRequest(
            data,
            HashMap(meta),
            operation
        )

        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body:  HttpRequestBody.fromJson(request)
        ))

        return if (res.status >= 200 && res.status < 300) {
            res
        } else {
            throw res.body.asJson<DaprException>()
        }
    }

    public func invokeActor(
        actorType: String,
        actorId: String,
        method: String,
        param: ?DataModel
    ): DataModel {
        if (actorType == "") {
            throw IllegalArgumentException("empty actorType")
        }
        if (actorId == "") {
            throw IllegalArgumentException("empty actorId")
        }
        if (method == "") {
            throw IllegalArgumentException("empty method")
        }
        let url = "http://${host}:${port}/v1.0/actors/${actorType}/${actorId}/method/${method}"
        let body = if (let Some(p) <- param) {
            p.toJson().toJsonString()
        } else {
            ""
        }
        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body:  HttpRequestBody.fromJson(body)
        ))

        return match (res.status) {
            case 500 => throw res.body.asJson<DaprException>()
            case _ => try {
                res.body.asJsonDataModel()
            } catch (_: Exception) {
                DataModelNull()
            }
        }
    }

    public func saveActorStateTransactionally(
        actorType: String,
        actorId: String,
        operations: Array<ActorStateOperation>
    ): Unit {
        if (actorType == "") {
            throw IllegalArgumentException("empty actorType")
        }
        if (actorId == "") {
            throw IllegalArgumentException("empty actorId")
        }

        var url = "http://${host}:${port}/v1.0/actors/${actorType}/${actorId}/state"
        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body:  HttpRequestBody.fromJson(operations)
        ))
        return match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func getActorState(
        actorType: String,
        actorId: String,
        key: String
    ): ?DataModel {
        if (actorType == "") {
            throw IllegalArgumentException("empty actorType")
        }
        if (actorId == "") {
            throw IllegalArgumentException("empty actorId")
        }
        if (key == "") {
            throw IllegalArgumentException("empty key")
        }

        var url = "http://${host}:${port}/v1.0/actors/${actorType}/${actorId}/state/${key}"
        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 200 => res.body.asJsonDataModel()
            case 204 => None
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func registerActorReminder(
        actorType: String,
        actorId: String,
        name: String,
        reminder: ActorReminder
    ): Unit {
        if (actorType == "") {
            throw IllegalArgumentException("empty actorType")
        }
        if (actorId == "") {
            throw IllegalArgumentException("empty actorId")
        }
        if (name == "") {
            throw IllegalArgumentException("empty name")
        }

        var url = "http://${host}:${port}/v1.0/actors/${actorType}/${actorId}/reminders/${name}"
        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body:  HttpRequestBody.fromJson(reminder)
        ))
        return match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func getActorReminder(
        actorType: String,
        actorId: String,
        name: String
    ): ?ActorReminder {
        if (actorType == "") {
            throw IllegalArgumentException("empty actorType")
        }
        if (actorId == "") {
            throw IllegalArgumentException("empty actorId")
        }
        if (name == "") {
            throw IllegalArgumentException("empty name")
        }

        var url = "http://${host}:${port}/v1.0/actors/${actorType}/${actorId}/reminders/${name}"
        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url),
        ))
        return match (res.status) {
            case 200 => res.body.asJson<Option<ActorReminder>>()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func unregisterActorReminder(
        actorType: String,
        actorId: String,
        name: String
    ): Unit {
        if (actorType == "") {
            throw IllegalArgumentException("empty actorType")
        }
        if (actorId == "") {
            throw IllegalArgumentException("empty actorId")
        }
        if (name == "") {
            throw IllegalArgumentException("empty name")
        }

        var url = "http://${host}:${port}/v1.0/actors/${actorType}/${actorId}/reminders/${name}"
        let res = httpClient.request(HttpRequest(
            method: HttpMethod.Delete,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func registerActorTimer(
        actorType: String,
        actorId: String,
        name: String,
        timer: ActorTimer
    ): Unit {
        if (actorType == "") {
            throw IllegalArgumentException("empty actorType")
        }
        if (actorId == "") {
            throw IllegalArgumentException("empty actorId")
        }
        if (name == "") {
            throw IllegalArgumentException("empty name")
        }

        var url = "http://${host}:${port}/v1.0/actors/${actorType}/${actorId}/timers/${name}"
        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body:  HttpRequestBody.fromJson(timer)
        ))
        return match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func unregisterActorTimer(
        actorType: String,
        actorId: String,
        name: String
    ): Unit {
        if (actorType == "") {
            throw IllegalArgumentException("empty actorType")
        }
        if (actorId == "") {
            throw IllegalArgumentException("empty actorId")
        }
        if (name == "") {
            throw IllegalArgumentException("empty name")
        }

        var url = "http://${host}:${port}/v1.0/actors/${actorType}/${actorId}/timers/${name}"
        let res = httpClient.request(HttpRequest(
            method: HttpMethod.Delete,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }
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

        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 200 => res.body.asJson<HashMap<String, String>>()
            case _ => throw res.body.asJson<DaprException>()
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

        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 200 =>
                res.body.asJson<HashMap<
                    String, HashMap<String, String>
                >>() |> map { entry =>
                    (entry as (String, Map<String, String>)).getOrThrow()
                } |> collectHashMap
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func getConfiguration(
        storeName: String,
        keys: Iterable<String>
    ): Map<String, ConfigurationItem> {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        var url = "http://${host}:${port}/v1.0/configuration/${storeName}"

        let query = Form()
        for (k in keys) {
            query.add("key", k)
        }

        if (!query.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 200 => res.body.asJson<HashMap<String, ConfigurationItem>>()
            case 204 => HashMap<String, ConfigurationItem>()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func subscribeConfiguration(
        storeName: String,
        keys: Iterable<String>
    ): String {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        var url = "http://${host}:${port}/v1.0/configuration/${storeName}/subscribe"

        let query = Form()
        for (k in keys) {
            query.add("key", k)
        }

        if (!query.isEmpty()) {
            url += "?${query.toEncodeString()}"
        }

        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 200 => res.body.asJson<SubscribeConfigurationResponse>().id
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func unsubscribeConfiguration(
        storeName: String,
        subscriptionId: String
    ): Unit {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        if (subscriptionId == "") {
            throw IllegalArgumentException("empty subscriptionId")
        }
        var url = "http://${host}:${port}/v1.0/configuration/${storeName}/${subscriptionId}/unsubscribe"

        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 200 | 500 => 
                let r = res.body.asJson<UnsubscribeConfigurationResponse>()
                if (r.ok ?? false) {
                    return
                } else {
                    throw DaprException("", r.message ?? "")
                }
            case _ => throw res.body.asJson<DaprException>()
        }   
    }

    public func lock(
        storeName: String,
        resourceId: String,
        lockOwner: String,
        expiryInSeconds: Int
    ): Bool {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        if (resourceId == "") {
            throw IllegalArgumentException("empty resourceId")
        }
        if (lockOwner == "") {
            throw IllegalArgumentException("empty resourceId")
        }
        if (expiryInSeconds <= 0) {
            throw IllegalArgumentException("expiryInSeconds cannot be negative or zero")
        }

        let request = LockRequest(
            resourceId,
            lockOwner,
            expiryInSeconds
        )

        var url = "http://${host}:${port}/v1.0-alpha1/lock/${storeName}"
        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body:  HttpRequestBody.fromJson(request)
        ))
        return match (res.status) {
            case 200 => res.body.asJson<LockResponse>().success
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func unlock(
        storeName: String,
        resourceId: String,
        lockOwner: String
    ): UnlockResponseStatus {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }
        if (resourceId == "") {
            throw IllegalArgumentException("empty resourceId")
        }
        if (lockOwner == "") {
            throw IllegalArgumentException("empty resourceId")
        }

        let request = UnlockRequest(
            resourceId,
            lockOwner
        )

        var url = "http://${host}:${port}/v1.0-alpha1/unlock/${storeName}"
        let res = httpClient.request(HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body:  HttpRequestBody.fromJson(request)
        ))
        return match (res.status) {
            case 200 => res.body.asJson<UnlockResponse>().status
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    /**
     * Perform health-check of Dapr sidecar.
     *
     * @return True if sidecar is healthy.
     */
    public func checkHealth(): Bool {
        var url = "http://${host}:${port}/v1.0/healthz"
        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return res.status >= 200 && res.status < 300
    }

    /**
     * Perform health-check of Dapr sidecar's outbound APIs.
     * 
     * @return True if sidecar is healthy.
     */
    public func checkOutboundHealth(): Bool {
        var url = "http://${host}:${port}/v1.0/healthz/outbound"
        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return res.status >= 200 && res.status < 300
    }

    /**
     * Calls checkOutboundHealth() until the sidecar is reporting as healthy.
     */
    public func waitForSidecar(): () -> Unit {
        let stopped = Box(false)
        let stop = { => stopped.value = true}
        while (true) {
            if (checkOutboundHealth()) {
                break
            }
            sleep(Duration.millisecond * 500)
        }
        return stop
    }

    public func getMetadata(): GetMetadataResponse {
        var url = "http://${host}:${port}/v1.0/metadata"

        let res = httpClient.request(HttpRequest(
            method: Get,
            url: URL.parse(url)
        ))
        return match (res.status) {
            case 200 => res.body.asJson<GetMetadataResponse>()
            case _ => throw Exception("getting metadata failed")
        }
    }

    public func setMetadata(attributeName: String, attributeValue: String): Unit {
        if (attributeName == "") {
            throw IllegalArgumentException("empty attributeName")
        }
        
        var url = "http://${host}:${port}/v1.0/metadata/${attributeName}"

        let res = httpClient.request(HttpRequest(
            method: Put,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["text/plain"])]),
            body:  HttpRequestBody.fromJson(attributeValue)
        ))
        if (res.status < 200 || res.status >= 300) {
            throw Exception("setting metadata failed")
        }
    }

    public func encrypt(
        storeName: String,
        stream: InputStream,
        keyName: String,
        encryptOptions: EncryptOptions
    ): InputStream {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }

        if (keyName == "") {
            throw IllegalArgumentException("empty keyName")
        }
        
        var url = "http://${host}:${port}/v1.0-alpha1/crypto/${storeName}/encrypt"

        let buffer = ByteBuffer()
        copy(stream, to: buffer)

        let res = httpClient.request(HttpRequest(
            method: Put,
            url: URL.parse(url),
            headers: HttpHeaders([
                ("Content-Type", ["application/octet-stream"]),
                ("dapr-key-name", [keyName]),
                ("dapr-key-wrap-algorithm", [encryptOptions.keyWrapAlgorithm.toString()]),
                ("dapr-omit-decryption-key-name", [encryptOptions.omitDecryptionKeyName?.toString() ?? ""]),
                ("dapr-decryption-key-name", [encryptOptions.decryptionKeyName ?? ""]),
                ("dapr-data-encryption-cipher", [encryptOptions.dataEncryptionCipher?.toString() ?? ""])
            ]),
            body:  HttpRequestBody.from(buffer.bytes())
        ))

        return match (res.status) {
            case 200 => res.body.asInputStream()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func decrypt(
        storeName: String,
        stream: InputStream,
        keyName: String
    ): InputStream {
        if (storeName == "") {
            throw IllegalArgumentException("empty storeName")
        }

        if (keyName == "") {
            throw IllegalArgumentException("empty keyName")
        }
        
        var url = "http://${host}:${port}/v1.0-alpha1/crypto/${storeName}/decrypt"

        let buffer = ByteBuffer()
        copy(stream, to: buffer)

        let res = httpClient.request(HttpRequest(
            method: Put,
            url: URL.parse(url),
            headers: HttpHeaders([
                ("Content-Type", ["application/octet-stream"]),
                ("dapr-key-name", [keyName])
            ]),
            body:  HttpRequestBody.fromJson(buffer.bytes())
        ))
        
        return match (res.status) {
            case 200 => res.body.asInputStream()
            case _ => throw res.body.asJson<DaprException>()
        }
    }

    public func scheduleJob(
        job: Job
    ): Unit {
        if (job.name == "") {
            throw IllegalArgumentException("empty job name")
        }
        var url = "http://${host}:${port}/v1.0-alpha1/jobs/${job.name}"

        let req = HttpRequest(
            method: Post,
            url: URL.parse(url),
            headers: HttpHeaders([("Content-Type", ["application/json"])]),
            body:  HttpRequestBody.fromJson(job)
        )
        let res = httpClient.request(req)
        match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }       
    }

    public func getJob(
        name: String
    ): Job {
        if (name == "") {
            throw IllegalArgumentException("empty job name")
        }
        var url = "http://${host}:${port}/v1.0-alpha1/jobs/${name}"

        let req = HttpRequest(
            method: Get,
            url: URL.parse(url)
        )
        let res = httpClient.request(req)
        match (res.status) {
            case 200 => res.body.asJson<Job>()
            case _ => throw res.body.asJson<DaprException>()
        }       
    }

    public func deleteJob(
        name: String
    ): Unit {
        if (name == "") {
            throw IllegalArgumentException("empty job name")
        }
        var url = "http://${host}:${port}/v1.0-alpha1/jobs/${name}"

        let req = HttpRequest(
            method: HttpMethod.Delete,
            url: URL.parse(url)
        )
        let res = httpClient.request(req)
        match (res.status) {
            case 204 => ()
            case _ => throw res.body.asJson<DaprException>()
        }       
    }
}

