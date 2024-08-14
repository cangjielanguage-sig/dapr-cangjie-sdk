package dapr_cangjie_sdk.test.client.http

import dapr_cangjie_sdk.*
import dapr_cangjie_sdk.client.exception.*
import dapr_cangjie_sdk.client.http.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import httpclient4cj.*
import serialization.serialization.*

@Test
class TestBulkPublish {
    @TestCase
    func bulkPublishEvent_withEmptyPubsubName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk//mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.bulkPublishEvent("", "mytopic", [])
        )
    }

    @TestCase
    func bulkPublishEvent_withEmptyTopic() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.bulkPublishEvent("mypubsub", "", [])
        )
    }

    @TestCase
    func bulkPublishEvent_wrapsException() {
        let client = TestDaprHttpClientBuilder()
            .code(404)
            .json("""
            {
                "errorCode": "ERR_PUBSUB_NOT_FOUND",
                "message": "pubsub mypubsub is not found"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.bulkPublishEvent("mypubsub", "mytopic", [])
        )
        @Assert(e.errorCode, "ERR_PUBSUB_NOT_FOUND")
        @Assert(e.msg, "pubsub mypubsub is not found")
    }
    
    @TestCase
    func bulkPublishEvent_fail() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
            {
                "failedEntries": [
                    {
                        "entryId": "1",
                        "error": "channel not initialized"
                    }
                ],
                "errorCode": "ERR_PUBSUB_PUBLISH_MESSAGE"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        
        let res = client.bulkPublishEvent("mypubsub", "mytopic", [
            "".serialize()
        ])

        @Assert(res.failedEntries.size, 1)
        @Assert(res.failedEntries[0].entryId, "1")
        @Assert(res.failedEntries[0].error, "channel not initialized")
    }

    @TestCase
    func bulkPublishEvent_withInvalidContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.bulkPublishEvent("mypubsub", "mytopic", [
                1.serialize()
            ])
        )
    }

    @TestCase
    func bulkPublishEvent_withNoContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let res = client.bulkPublishEvent("mypubsub", "mytopic", [])
        @Assert(res.failedEntries.size, 0)
    }

    @TestCase
    func bulkPublishEvent_withNoContent_withMetaData() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.rawPayload"), "true")
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let res = client.bulkPublishEvent(
            "mypubsub", "mytopic", [],
            HashMap<String, String>([
                ("rawPayload", "true")
            ])
        )
        @Assert(res.failedEntries.size, 0)
    }

    @TestCase
    func bulkPublishEvent_withStringContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let res = client.bulkPublishEvent("mypubsub", "mytopic", [
            "content".serialize()
        ])
        @Assert(res.failedEntries.size, 0)
    }
    
    @TestCase
    func publishEvent_withStringContent_withMetaData() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.rawPayload"), "true")
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let res = client.bulkPublishEvent("mypubsub", "mytopic", [
                "content".serialize()
            ],
            HashMap<String, String>([
                ("rawPayload", "true")
            ])
        )
        @Assert(res.failedEntries.size, 0)
    }

    @TestCase
    func publishEvent_withJsonContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let res = client.bulkPublishEvent("mypubsub", "mytopic", [
                HashMap<String, String>([
                    ("id", "1")
                ]).serialize()
            ],
        )
        @Assert(res.failedEntries.size, 0)
    }
    
    @TestCase
    func publishEvent_withJsonContent_withMetaData() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.rawPayload"), "true")
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let res = client.bulkPublishEvent("mypubsub", "mytopic", [
                HashMap<String, String>([
                    ("id", "1")
                ]).serialize()
            ],
            HashMap<String, String>([
                ("rawPayload", "true")
            ])
        )
        @Assert(res.failedEntries.size, 0)
    }

    @TestCase
    func publishEvent_withCloudEventContent() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let res = client.bulkPublishEvent("mypubsub", "mytopic", [
            CloudEventBuilder<String>()
                .id("A-123456")
                .source("mysource")
                .eventType("mytype")
                .build().serialize()
        ])
        @Assert(res.failedEntries.size, 0)
    }
    
    @TestCase
    func publishEvent_withCloudEventContent_withMetaData() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.rawPayload"), "true")
                @Assert(req.getUrl().path, "/v1.0-alpha1/publish/bulk/mypubsub/mytopic")
                let body = req.getBody().getOrThrow()
                @Assert(body.contentType().getOrThrow().getType(), "application")
                @Assert(body.contentType().getOrThrow().getSubtype(), "json")
            }
            .build()

        let res = client.bulkPublishEvent("mypubsub", "mytopic", [
                CloudEventBuilder<String>()
                    .id("A-123456")
                    .source("mysource")
                    .eventType("mytype")
                    .build().serialize()
            ],
            HashMap<String, String>([
                ("rawPayload", "true")
            ])
        )
        @Assert(res.failedEntries.size, 0)
    }
}