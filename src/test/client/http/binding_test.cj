package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*
import hongtools.macros.*

@HTSerializable
private class TestData {
    TestData(
        let message: String
    ) {}
}

@Test
class BindingTest {
    @TestCase
    func invokeBinding_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/bindings/kafka-binding")
            }
            .build()

        client.invokeBinding("kafka-binding", "create", TestData("Hi").serialize())       
    }

    @TestCase
    func invokeBinding_emptyBindingName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/bindings/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.invokeBinding("", "create", TestData("Hi").serialize())       
        )
    }

    @TestCase
    func invokeBinding_emptyOperation() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/bindings/kafka-binding")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.invokeBinding("kafka-binding", "", TestData("Hi").serialize())       
        )
    }

    @TestCase
    func invokeBinding_storeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
            {
                "errorCode": "ERR_INVOKE_OUTPUT_BINDING",
                "message": "error invoking output binding kafka-binding: couldn't find output binding kafka-binding"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/bindings/kafka-binding")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.invokeBinding("kafka-binding", "create", TestData("Hi").serialize())       
        )
        @Assert(e.errorCode, "ERR_INVOKE_OUTPUT_BINDING")
        @Assert(e.msg, "error invoking output binding kafka-binding: couldn't find output binding kafka-binding")
    }

    @TestCase
    func invokeBinding_unsupportedOperation() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
            {
                "errorCode": "ERR_INVOKE_OUTPUT_BINDING",
                "message": "error invoking output binding kafka-binding: does not support operation create. supoorted operations:create"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/bindings/kafka-binding")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.invokeBinding("kafka-binding", "create", TestData("Hi").serialize())       
        )
        @Assert(e.errorCode, "ERR_INVOKE_OUTPUT_BINDING")
        @Assert(e.msg, "error invoking output binding kafka-binding: does not support operation create. supoorted operations:create")
    }
}