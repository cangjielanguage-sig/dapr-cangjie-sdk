package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTBuilder
@HTSerializable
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

@HTBuilder
@HTSerializable
public class AppConnectionProperties {
    public AppConnectionProperties(
        public var port: Int,
        public var protocol: String,
        public var channelAddress: String,
        public var maxConcurrency: ?Int,
        public var health: ?Health
    ) {}
}

@HTBuilder
@HTSerializable
public class Health {
    public Health(
        public var healthCheckPath: ?String,
        public var healthProbeInterval: String,
        public var healthProbeTimeout: String,
        public var healthThreshold: Int
    ) {}
}

@HTBuilder
@HTSerializable
public class Subscription {
    public Subscription(
        @HTProperty[type] public var subscriptionType: String,
        public var pubsubname: String,
        public var topic: String,
        public var deadLetterTopic: String,
        public var metadata: ?HashMap<String, String>,
        public var rules: ?Array<Rule>
    ) {}
}

@HTBuilder
@HTSerializable
public class Rule {
    public Rule(
        @HTProperty[match] public var ruleMatch: String,
        public var path: String
    ) {}
}

@HTBuilder
@HTSerializable
public class HttpEndpoint {
    public HttpEndpoint(
        public var name: String
    ) {}
}

@HTBuilder
@HTSerializable
public class Component {
    public Component(
        public var name: String,
        @HTProperty[type] public var componentType: String,
        public var version: String,
        public var capabilities: ?Array<String>
    ) {}
}

@HTBuilder
@HTSerializable
public class Actor {
    public Actor(
        @HTProperty[type] public var actorType: String,
        public var count: ?Int
    ) {}
}
