package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*

@Test
class MetadataTest {
    @TestCase
    func getMetadata_success() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
                {
                    "id": "myApp",
                    "runtimeVersion": "1.12.0",
                    "enabledFeatures": [
                        "ServiceInvocationStreaming"
                    ],
                    "actors": [
                        {
                            "type": "DemoActor"
                        }
                    ],
                    "components": [
                        {
                            "name": "pubsub",
                            "type": "pubsub.redis",
                            "version": "v1"
                        },
                        {
                            "name": "statestore",
                            "type": "state.redis",
                            "version": "v1",
                            "capabilities": [
                                "ETAG",
                                "TRANSACTIONAL",
                                "ACTOR"
                            ]
                        }
                    ],
                    "httpEndpoints": [
                        {
                            "name": "my-backend-api"
                        }
                    ],
                    "subscriptions": [
                        {
                            "type": "DECLARATIVE",
                            "pubsubname": "pubsub",
                            "topic": "orders",
                            "deadLetterTopic": "",
                            "metadata": {
                                "ttlInSeconds": "30"
                            },
                            "rules": [
                                {
                                    "match": "%!s(<nil>)",
                                    "path": "orders"
                                }
                            ]
                        }
                    ],
                    "extended": {
                        "appCommand": "uvicorn --port 3000 demo_actor_service:app",
                        "appPID": "98121",
                        "cliPID": "98114",
                        "daprRuntimeVersion": "1.12.0"
                    },
                    "appConnectionProperties": {
                        "port": 3000,
                        "protocol": "http",
                        "channelAddress": "127.0.0.1",
                        "health": {
                            "healthProbeInterval": "5s",
                            "healthProbeTimeout": "500ms",
                            "healthThreshold": 3
                        }
                    }
                }
            """)
            .request{ req =>
                @Assert(req.url.path, "/v1.0/metadata")
            }
            .build()

        let r = client.getMetadata()    
        @Assert(r.id, "myApp")
        @Assert(r.runtimeVersion, "1.12.0")
        @Assert(r.enabledFeatures?.size, 1)
        @Assert(r.enabledFeatures?[0], "ServiceInvocationStreaming")
        @Assert(r.actors?.size, 1)
        @Assert(r.actors?[0].actorType, "DemoActor")
        @Assert(r.components?.size, 2)
        @Assert(r.components?[0].name, "pubsub")
        @Assert(r.components?[0].componentType, "pubsub.redis")
        @Assert(r.components?[0].version, "v1")
        @Assert(r.components?[1].name, "statestore")
        @Assert(r.components?[1].componentType, "state.redis")
        @Assert(r.components?[1].version, "v1")
        @Assert(r.components?[1].capabilities?.size, 3)
        @Assert(r.components?[1].capabilities?[0], "ETAG")
        @Assert(r.components?[1].capabilities?[1], "TRANSACTIONAL")
        @Assert(r.components?[1].capabilities?[2], "ACTOR")
        @Assert(r.httpEndpoints?.size, 1)
        @Assert(r.httpEndpoints?[0].name, "my-backend-api")
        @Assert(r.subscriptions?.size, 1)
        @Assert(r.subscriptions?[0].subscriptionType, "DECLARATIVE")
        @Assert(r.subscriptions?[0].pubsubname, "pubsub")
        @Assert(r.subscriptions?[0].topic, "orders")
        @Assert(r.subscriptions?[0].deadLetterTopic, "")
        @Assert(r.subscriptions?[0].metadata?["ttlInSeconds"], "30")
        @Assert(r.subscriptions?[0].rules?.size, 1)
        @Assert(r.subscriptions?[0].rules?[0].ruleMatch, "%!s(<nil>)")
        @Assert(r.subscriptions?[0].rules?[0].path, "orders")
        @Assert(r.extended?["appCommand"], "uvicorn --port 3000 demo_actor_service:app")
        @Assert(r.extended?["appPID"], "98121")
        @Assert(r.extended?["cliPID"], "98114")
        @Assert(r.extended?["daprRuntimeVersion"], "1.12.0")
        @Assert(r.appConnectionProperties.port, 3000)
        @Assert(r.appConnectionProperties.protocol, "http")
        @Assert(r.appConnectionProperties.channelAddress, "127.0.0.1")
        @Assert(r.appConnectionProperties.health?.healthProbeInterval, "5s")
        @Assert(r.appConnectionProperties.health?.healthProbeTimeout, "500ms")
        @Assert(r.appConnectionProperties.health?.healthThreshold, 3)
    }

    @TestCase
    func getMetadata_failure() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.path, "/v1.0/metadata")
            }
            .build()

        @AssertThrows(client.getMetadata())
    }

    @TestCase
    func setMetadata_success() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.url.path, "/v1.0/metadata/a")
            }
            .build()

        client.setMetadata("a", "b")
    }

    @TestCase
    func setMetadata_emptyKey() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.url.path, "/v1.0/metadata/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.setMetadata("", "b")
        )
    }

    @TestCase
    func setMetadata_failure() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.path, "/v1.0/metadata/a")
            }
            .build()

        @AssertThrows(client.setMetadata("a", "b"))
    }
}