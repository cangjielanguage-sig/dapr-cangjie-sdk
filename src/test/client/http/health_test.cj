package dapr_cangjie_sdk.test.client.http

import dapr_cangjie_sdk.client.http.*
import std.unittest.*
import std.unittest.testmacro.*
import std.sync.*
import std.time.*

@Test
class TestHealth {
    @TestCase
    func checkHealth_ready() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request { req =>
                @Assert(req.getUrl().path, "/v1.0/healthz")
            }
            .build()

        @Assert(client.checkHealth(), true)
    }

    @TestCase
    func checkHealth_notReady() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request { req =>
                @Assert(req.getUrl().path, "/v1.0/healthz")
            }
            .build()

        @Assert(client.checkHealth(), false)
    }

    @TestCase
    func checkOutboundHealth_ready() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request { req =>
                @Assert(req.getUrl().path, "/v1.0/healthz/outbound")
            }
            .build()

        @Assert(client.checkOutboundHealth(), true)
    }

    @TestCase
    func checkOutboundHealth_notReady() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request { req =>
                @Assert(req.getUrl().path, "/v1.0/healthz/outbound")
            }
            .build()

        @Assert(client.checkOutboundHealth(), false)
    }

    @TestCase
    func waitForSideCar_ready() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request { req =>
                @Assert(req.getUrl().path, "/v1.0/healthz/outbound")
            }
            .build()
        client.waitForSidecar()
    }

    @TestCase
    func waitForSideCar_notReady() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request { req =>
                @Assert(req.getUrl().path, "/v1.0/healthz/outbound")
            }
            .build()
        let stop = Box({ => })
        spawn { => 
            stop.value = client.waitForSidecar()
            @Assert(false)
        }
        sleep(Duration.second)
        stop.value()
    }
}