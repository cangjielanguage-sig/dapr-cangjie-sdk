package dapr_cangjie_sdk.test.client.http

import dapr_cangjie_sdk.client.http.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import httpclient4cj.*

@Test
class TestInvoke {
    @TestCase
    func invokeMethod_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("queryArg1"), "v1")
                @Assert(req.getUrl().queryForm.get("queryArg2"), "v2")
                @Assert(req.getUrl().path, "/v1.0/invoke/test-service/method/test")
            }
            .build()

        client.invokeMethod("test-service", "test", Request
            .builder().get().url("http://a/?queryArg1=v1&queryArg2=v2")
            .build())       
    }

    @TestCase
    func invokeMethod_withoutAppId() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("queryArg1"), "v1")
                @Assert(req.getUrl().queryForm.get("queryArg2"), "v2")
                @Assert(req.getUrl().path, "/v1.0/invoke//method/test")
            }
            .build()

        @AssertThrows[IllegalArgumentException]({
            client.invokeMethod("", "test", Request
                .builder().get().url("http://a/?queryArg1=v1&queryArg2=v2")
                .build())       
        })
    }

    @TestCase
    func invokeMethod_withoutMethodName() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("queryArg1"), "v1")
                @Assert(req.getUrl().queryForm.get("queryArg2"), "v2")
                @Assert(req.getUrl().path, "/v1.0/invoke/test-service/method/")
            }
            .build()

        @AssertThrows[IllegalArgumentException]({
            client.invokeMethod("test-service", "", Request
                .builder().get().url("http://a/?queryArg1=v1&queryArg2=v2")
                .build())       
        })
    }
}