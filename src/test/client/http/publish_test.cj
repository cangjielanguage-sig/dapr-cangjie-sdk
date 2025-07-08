package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*

@Test
class PublishTest {
    @TestCase
    func publishEvent_withEmptyPubsubName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/publish//mytopic")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.publishEvent("", "mytopic")
        )
    }

    @TestCase
    func publishEvent_withEmptyTopic() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/publish/mypubsub/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.publishEvent("mypubsub", "")
        )
    }

    @TestCase
    func publishEvent_wrapsException() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
            {
                "errorCode": "ERR_PUBSUB_PUBLISH_MESSAGE",
                "message": "error when publish to topic mytopic in pubsub mypubsub: channel not initialized"
            }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.publishEvent("mypubsub", "mytopic")
        )
        @Assert(e.errorCode, "ERR_PUBSUB_PUBLISH_MESSAGE")
        @Assert(e.msg, "error when publish to topic mytopic in pubsub mypubsub: channel not initialized")
    }
    
    @TestCase
    func publishEvent_withNoContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
            }
            .build()

        client.publishEvent("mypubsub", "mytopic")
    }
    
    @TestCase
    func publishEvent_withNoContent_withMetaData() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.get("metadata.rawPayload"), "true")
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
            }
            .build()

        client.publishEvent("mypubsub", "mytopic", HashMap<String, String>([
            ("rawPayload", "true")
        ]))
    }

    @TestCase
    func publishEvent_withStringContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
            }
            .build()

        client.publishEvent("mypubsub", "mytopic", "content".serialize())
    }
    
    @TestCase
    func publishEvent_withStringContent_withMetaData() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.get("metadata.rawPayload"), "true")
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
            }
            .build()

        client.publishEvent("mypubsub", "mytopic",
            "content".serialize(),
            HashMap<String, String>([
                ("rawPayload", "true")
            ])
        )
    }

    @TestCase
    func publishEvent_withJsonContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
                @Assert(req.headers.getFirst("Content-Type"), ["application/json"])
            }
            .build()

        client.publishEvent("mypubsub", "mytopic", HashMap<String, String>([
            ("id", "1")
        ]).serialize())
    }
    
    @TestCase
    func publishEvent_withJsonContent_withMetaData() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.get("metadata.rawPayload"), "true")
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
                @Assert(req.headers.getFirst("Content-Type"), ["application/json"])
            }
            .build()

        client.publishEvent("mypubsub", "mytopic",
            HashMap<String, String>([
                ("id", "1")
            ]).serialize(),
            HashMap<String, String>([
                ("rawPayload", "true")
            ])
        )
    }

    @TestCase
    func publishEvent_withCloudEventContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
                @Assert(req.headers.getFirst("Content-Type"), "application/cloudevents+json")
            }
            .build()

        client.publishEvent("mypubsub", "mytopic", CloudEventBuilder<String>()
            .id("A-123456")
            .source("mysource")
            .eventType("mytype")
            .build().serialize())
    }
    
    @TestCase
    func publishEvent_withCloudEventContent_withMetaData() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.get("metadata.rawPayload"), "true")
                @Assert(req.url.path, "/v1.0/publish/mypubsub/mytopic")
                @Assert(req.headers.getFirst("Content-Type"), "application/cloudevents+json")
            }
            .build()

        client.publishEvent("mypubsub", "mytopic", 
            CloudEventBuilder<String>()
                .id("A-123456")
                .source("mysource")
                .eventType("mytype")
                .build().serialize(),
            HashMap<String, String>([
                ("rawPayload", "true")
            ])
        )
    }
}