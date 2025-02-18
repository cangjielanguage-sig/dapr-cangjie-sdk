package dapr_cangjie_sdk.tea.subscription

public class Subscriptions <: Serializable<Subscriptions> {
    private let subscriptions = HashMap<String, HashMap<String, Subscription>>()
    public Subscriptions(
        private let tea: Tea
    ) {}

    private func getSubscription(pubsubName: String, topic: String): Subscription {
        let pubsub = if (let Some(v) <- subscriptions.get(pubsubName)) {
            v
        } else {
            let t = HashMap<String, Subscription>()
            subscriptions[pubsubName] = t
            t
        }

        return if (let Some(v) <- pubsub.get(topic)) {
            v
        } else {
            let t = Subscription()
            pubsub[topic] = t
            t
        }
    }

    public func add(pubsubName: String, topic: String, defaultPath: String, metadata: ?HashMap<String, String>): Unit {
        let subscription = getSubscription(pubsubName, topic)
        subscription.routes.default = defaultPath
        if (let Some(newMeta) <- metadata) {
            if (let Some(oldMeta) <- subscription.metadata) {
                oldMeta.add(all: newMeta)
            } else {
                subscription.metadata = newMeta
            }
        }
    }

    public func add(pubsubName: String, topic: String, ruleMatch: String, rulePath: String, metadata: ?HashMap<String, String>): Unit {
        let subscription = getSubscription(pubsubName, topic)
        subscription.routes.rules.add(Rule(ruleMatch, rulePath))
        if (let Some(newMeta) <- metadata) {
            if (let Some(oldMeta) <- subscription.metadata) {
                oldMeta.add(all: newMeta)
            } else {
                subscription.metadata = newMeta
            }
        }
    }

    public func mapHandler(): Unit {
        let subscribeJson = serialize().toJson().toJsonString().toArray()
        tea.get("/dapr/subscribe") { ctx => 
            ctx.setContentType("application/json")
            ctx.setStatusCode(200)
            ctx.send(subscribeJson)
        }
    }

    public func serialize(): DataModel {
        let result = DataModelSeq()
        for ((pubsubName, pubsub) in subscriptions) {
            for ((topic, sub) in pubsub) {
                let subscription = DataModelStruct()
                    .add(field("pubsubname", pubsubName))
                    .add(field("topic", topic))
                    .add(field("routes", sub.routes))
                if (let Some(metadata) <- sub.metadata) {
                    subscription.add(field("metadata", metadata))
                }
                
                result.add(subscription)
            }
        }
        return result
    }

    public static func deserialize(_: DataModel): Subscriptions {
        throw UnsupportedException()
    }
}

public class Subscription {
    public var routes = Routes()
    public var metadata = None<HashMap<String, String>>
}

public class Routes <: Serializable<Routes> {
    public Routes(
        public var rules: ArrayList<Rule>,
        public var default: ?String
    ) {}

    public init() {
        this(ArrayList(), None)
    }

    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("rules", rules))
            .add(field("default", default))
    }

    public static func deserialize(dm: DataModel): Routes {
        let dms = match (dm) {
            case dms: DataModelStruct => dms
            case _ => throw Exception("The DataModel is not a DataModelStruct")
        }
        return Routes(
            dms.get("rules") |> ArrayList<Rule>.deserialize,
            dms.get("default") |> Option<String>.deserialize
        )
    }
}

public class Rule <: Serializable<Rule> {
    public Rule(
        public let `match`: String,
        public let path: String
    ) {}

    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("match", `match`))
            .add(field("path", path))
    }

    public static func deserialize(dm: DataModel): Rule {
        let dms = match (dm) {
            case dms: DataModelStruct => dms
            case _ => throw Exception("The DataModel is not a DataModelStruct")
        }
        return Rule(
            dms.get("match") |> String.deserialize,
            dms.get("path") |> String.deserialize
        )
    }
}
