package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*

@Test
class InvokeTest {
    @TestCase
    func invokeMethod_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.url.queryForm.get("queryArg1"), "v1")
                @Assert(req.url.queryForm.get("queryArg2"), "v2")
                @Assert(req.url.path, "/v1.0/invoke/test-service/method/test")
            }
            .build()

        client.invokeMethod("test-service", "test", HttpRequest(
            method: Get,
            url: URL.parse("http://a/?queryArg1=v1&queryArg2=v2")
        ))
    }

    @TestCase
    func invokeMethod_withoutAppId() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.url.queryForm.get("queryArg1"), "v1")
                @Assert(req.url.queryForm.get("queryArg2"), "v2")
                @Assert(req.url.path, "/v1.0/invoke//method/test")
            }
            .build()

        @AssertThrows[IllegalArgumentException]({
            client.invokeMethod("", "test", HttpRequest(
                method: Get,
                url: URL.parse("http://a/?queryArg1=v1&queryArg2=v2")
            ))
        })
    }

    @TestCase
    func invokeMethod_withoutMethodName() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.url.queryForm.get("queryArg1"), "v1")
                @Assert(req.url.queryForm.get("queryArg2"), "v2")
                @Assert(req.url.path, "/v1.0/invoke/test-service/method/")
            }
            .build()

        @AssertThrows[IllegalArgumentException]({
            client.invokeMethod("test-service", "", HttpRequest(
                method: Get,
                url: URL.parse("http://a/?queryArg1=v1&queryArg2=v2")
            ))
        })
    }
}