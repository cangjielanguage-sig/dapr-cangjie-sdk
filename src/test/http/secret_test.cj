package dapr_cangjie_sdk.test.http

import dapr_cangjie_sdk.client.http.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import httpclient4cj.*

@Test
class TestSecret {
    @TestCase
    func getSecret_validRequest() {
         let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
            {
                "k1": "v1",
                "k2": "v2"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.m1"), "meta1")
                @Assert(req.getUrl().queryForm.get("metadata.m2"), "meta2")
                @Assert(req.getUrl().path, "/v1.0/secrets/teststore/k1")
            }
            .build()

        let res = client.getSecret("teststore", "k1", HashMap<String, String>([
            ("m1", "meta1"),
            ("m2", "meta2")
        ]))
        @Assert(res["k1"], "v1")       
    }

    @TestCase
    func getSecret_returnSingleSecret() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
            {
                "k1": "v1"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0/secrets/teststore/k1")
            }
            .build()

        let res = client.getSecret("teststore", "k1")
        @Assert(res["k1"], "v1")
    }

    @TestCase
    func getSecret_returnMultipleSecret() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
            {
                "k1": "v1",
                "k2": "v2"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0/secrets/teststore/k1")
            }
            .build()

        let res = client.getSecret("teststore", "k1")
        @Assert(res["k1"], "v1")
        @Assert(res["k2"], "v2")
    }

    @TestCase
    func getSecret_withoutStore() {
        let client = TestDaprHttpClientBuilder()
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0/secrets//k1")
            }
            .build()

        @AssertThrows[IllegalArgumentException]({
            client.getSecret("", "k1")
        })
    }

    @TestCase
    func getSecret_withoutKey() {
        let client = TestDaprHttpClientBuilder()
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0/secrets/teststore/")
            }
            .build()

        @AssertThrows[IllegalArgumentException]({
            client.getSecret("teststore", "")
        })
    }
}