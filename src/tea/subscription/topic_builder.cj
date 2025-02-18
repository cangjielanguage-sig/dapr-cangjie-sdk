package dapr_cangjie_sdk.tea.subscription

public class TopicBuilder {
    private var topicPubsubName = None<String>
    private var topicTopic = None<String>
    private var topicRule = None<String>
    private var topicPath = None<String>
    private var topicMetadata = None<HashMap<String, String>>
    private let oldHooks: Hooks
    protected TopicBuilder(
        private let tea: Tea
    ) {
        oldHooks = tea.hooks.clone()
        tea.hooks.registerOnRoute { route =>
            topicPath = route.path
            addSubscription()
            tea.hooks = oldHooks
        }
    }

    public func pubsubName(pubsubName: String): TopicBuilder {
        topicPubsubName = pubsubName
        return this
    }

    public func topic(topic: String): TopicBuilder {
        topicTopic = topic
        return this
    }

    public func rule(rule: String): TopicBuilder {
        topicRule = rule
        return this
    }

    public func rawPayload(enable: Bool): TopicBuilder {
        return metadata("rawPayload", enable.toString())
    }

    public func rawPayload(): TopicBuilder {
        return rawPayload(true)
    }

    public func metadata(key: String, value: String): TopicBuilder {
        if (let Some(v) <- topicMetadata) {
            v[key] = value
        } else {
            topicMetadata = HashMap<String, String>((key, value))
        }
        return this
    }

    private func addSubscription(): Unit {
        if (let Some(r) <- topicRule) {
            tea.subscriptions.add(
                topicPubsubName.getOrThrow { => Exception("empty pubsub name") },
                topicTopic.getOrThrow { => Exception("empty topic name") },
                r,
                topicPath.getOrThrow { => Exception("cannot get route path") },
                topicMetadata
            )
        } else {
            tea.subscriptions.add(
                topicPubsubName.getOrThrow { => Exception("empty pubsub name") },
                topicTopic.getOrThrow { => Exception("empty topic name") },
                topicPath.getOrThrow { => Exception("cannot get route path") },
                topicMetadata
            )
        }
    }

    public func get(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.get(path, handler, middleware)
    }
    public func head(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.head(path, handler, middleware)
    }
    public func post(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.post(path, handler, middleware)
    }
    public func put(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.put(path, handler, middleware)
    }
    public func delete(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.delete(path, handler, middleware)
    }
    public func connect(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.connect(path, handler, middleware)
    }
    public func options(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.options(path, handler, middleware)
    }
    public func trace(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.trace(path, handler, middleware)
    }
    public func patch(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.patch(path, handler, middleware)
    }
    public func all(path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.all(path, handler, middleware)
    }

    public func get(path: String, handler: HandlerFunc): IRouter {
        return tea.get(path, handler)
    }
    public func head(path: String, handler: HandlerFunc): IRouter {
        return tea.head(path, handler)
    }
    public func post(path: String, handler: HandlerFunc): IRouter {
        return tea.post(path, handler)
    }
    public func put(path: String, handler: HandlerFunc): IRouter {
        return tea.put(path, handler)
    }
    public func delete(path: String, handler: HandlerFunc): IRouter {
        return tea.delete(path, handler)
    }
    public func connect(path: String, handler: HandlerFunc): IRouter {
        return tea.connect(path, handler)
    }
    public func options(path: String, handler: HandlerFunc): IRouter {
        return tea.options(path, handler)
    }
    public func trace(path: String, handler: HandlerFunc): IRouter {
        return tea.trace(path, handler)
    }
    public func patch(path: String, handler: HandlerFunc): IRouter {
        return tea.patch(path, handler)
    }
    public func all(path: String, handler: HandlerFunc): IRouter {
        return tea.all(path, handler)
    }

    public func add(methods: Array<String>, path: String, handler: Handler, middleware: Array<Handler>): IRouter {
        return tea.add(methods, path, handler, middleware)
    }
    public func add(methods: Array<String>, path: String, handler: HandlerFunc, middleware: Array<HandlerFunc>): IRouter {
        return tea.add(methods, path, handler, middleware)
    }

    public func route(path: String): IRegister {
        return tea.route(path)
    }
    public func group(prefix: String, handlers: Array<Handler>): IRouter {
        return tea.group(prefix, handlers)
    }
}