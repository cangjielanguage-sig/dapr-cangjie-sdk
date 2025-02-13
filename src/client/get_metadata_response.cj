package dapr_cangjie_sdk.client

public class GetMetadataResponse {
    public GetMetadataResponse(
        // Application ID
        public var id: String,
        // Version of the Dapr runtime
        public var runtimeVersion: String,
        // List of features enabled by Dapr Configuration, see https://docs.dapr.io/operations/configuration/preview-features/
        public var enabledFeatures: ?Array<String>,
        // An array of registered actors metadata
        public var actors: ?Array<Actor>,
        // An array of loaded components metadata
        public var components: ?Array<Component>,
        // An array of loaded HttpEndpoints metadata
        public var httpEndpoints: ?Array<HttpEndpoint>,
        // An array of pub/sub subscriptions metadata
        public var subscriptions: ?Array<Subscription>,
        // List of custom attributes as key-value pairs, where key is the attribute name
        public var extended: ?HashMap<String, String>,
        // App connection properties
        public var appConnectionProperties: AppConnectionProperties
    ) {}
}

extend GetMetadataResponse <: Serializable<GetMetadataResponse> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("id", id))
            .add(field("runtimeVersion", runtimeVersion))
            .add(field("enabledFeatures", enabledFeatures))
            .add(field("actors", actors))
            .add(field("components", components))
            .add(field("httpEndpoints", httpEndpoints))
            .add(field("subscriptions", subscriptions))
            .add(field("extended", extended))
            .add(field("appConnectionProperties", appConnectionProperties))
    }
    public static func deserialize(
        dm: DataModel
    ): GetMetadataResponse {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return GetMetadataResponse( 
            String.deserialize(dms.get("id")),
            String.deserialize(dms.get("runtimeVersion")),
            Option<Array<String>>.deserialize(dms.get("enabledFeatures")),
            Option<Array<Actor>>.deserialize(dms.get("actors")),
            Option<Array<Component>>.deserialize(dms.get("components")),
            Option<Array<HttpEndpoint>>.deserialize(dms.get("httpEndpoints")),
            Option<Array<Subscription>>.deserialize(dms.get("subscriptions")),
            Option<HashMap<String, String>>.deserialize(dms.get("extended")),
            AppConnectionProperties.deserialize(dms.get("appConnectionProperties"))
        )
    }
}

public class AppConnectionProperties {
    public AppConnectionProperties(
        public var port: Int,
        public var protocol: String,
        public var channelAddress: String,
        public var maxConcurrency: ?Int,
        public var health: ?Health
    ) {}
}

extend AppConnectionProperties <: Serializable<AppConnectionProperties> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("port", port))
            .add(field("protocol", protocol))
            .add(field("channelAddress", channelAddress))
            .add(field("maxConcurrency", maxConcurrency))
            .add(field("health", health))
    }
    public static func deserialize(
        dm: DataModel
    ): AppConnectionProperties {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return AppConnectionProperties( 
            Int64.deserialize(dms.get("port")),
            String.deserialize(dms.get("protocol")),
            String.deserialize(dms.get("channelAddress")),
            Option<Int64>.deserialize(dms.get("maxConcurrency")),
            Option<Health>.deserialize(dms.get("health"))
        )
    }
}

public class Health {
    public Health(
        public var healthCheckPath: ?String,
        public var healthProbeInterval: String,
        public var healthProbeTimeout: String,
        public var healthThreshold: Int
    ) {}
}

extend Health <: Serializable<Health> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("healthCheckPath", healthCheckPath))
            .add(field("healthProbeInterval", healthProbeInterval))
            .add(field("healthProbeTimeout", healthProbeTimeout))
            .add(field("healthThreshold", healthThreshold))
    }
    public static func deserialize(
        dm: DataModel
    ): Health {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return Health( 
            Option<String>.deserialize(dms.get("healthCheckPath")),
            String.deserialize(dms.get("healthProbeInterval")),
            String.deserialize(dms.get("healthProbeTimeout")),
            Int64.deserialize(dms.get("healthThreshold"))
        )
    }
}

public class Subscription {
    public Subscription(
        public var subscriptionType: String,
        public var pubsubname: String,
        public var topic: String,
        public var deadLetterTopic: String,
        public var metadata: ?HashMap<String, String>,
        public var rules: ?Array<Rule>
    ) {}
}

extend Subscription <: Serializable<Subscription> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("type", subscriptionType))
            .add(field("pubsubname", pubsubname))
            .add(field("topic", topic))
            .add(field("deadLetterTopic", deadLetterTopic))
            .add(field("metadata", metadata))
            .add(field("rules", rules))
    }
    public static func deserialize(
        dm: DataModel
    ): Subscription {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return Subscription( 
            String.deserialize(dms.get("type")),
            String.deserialize(dms.get("pubsubname")),
            String.deserialize(dms.get("topic")),
            String.deserialize(dms.get("deadLetterTopic")),
            Option<HashMap<String, String>>.deserialize(dms.get("metadata")),
            Option<Array<Rule>>.deserialize(dms.get("rules"))
        )
    }
}

public class Rule {
    public Rule(
        public var ruleMatch: String,
        public var path: String
    ) {}
}

extend Rule <: Serializable<Rule> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("match", ruleMatch))
            .add(field("path", path))
    }
    public static func deserialize(
        dm: DataModel
    ): Rule {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return Rule( 
            String.deserialize(dms.get("match")),
            String.deserialize(dms.get("path"))
        )
    }
}


public class HttpEndpoint {
    public HttpEndpoint(
        public var name: String
    ) {}
}

extend HttpEndpoint <: Serializable<HttpEndpoint> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("name", name))
    }
    public static func deserialize(
        dm: DataModel
    ): HttpEndpoint {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return HttpEndpoint( 
            String.deserialize(dms.get("name"))
        )
    }
}

public class Component {
    public Component(
        public var name: String,
        public var componentType: String,
        public var version: String,
        public var capabilities: ?Array<String>
    ) {}
}

extend Component <: Serializable<Component> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("name", name))
            .add(field("type", componentType))
            .add(field("version", version))
            .add(field("capabilities", capabilities))
    }
    public static func deserialize(
        dm: DataModel
    ): Component {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return Component( 
            String.deserialize(dms.get("name")),
            String.deserialize(dms.get("type")),
            String.deserialize(dms.get("version")),
            Option<Array<String>>.deserialize(dms.get("capabilities"))
        )
    }
}

public class Actor {
    public Actor(
        public var actorType: String,
        public var count: ?Int
    ) {}
}

extend Actor <: Serializable<Actor> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("type", actorType))
            .add(field("count", count))
    }
    public static func deserialize(
        dm: DataModel
    ): Actor {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return Actor( 
            String.deserialize(dms.get("type")),
            Option<Int64>.deserialize(dms.get("count"))
        )
    }
}