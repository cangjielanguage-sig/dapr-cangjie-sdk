package dapr_cangjie_sdk.test

import std.unittest.testmacro.*

@Test
class CloudEventBuilderTest {
    @TestCase
    func build_withNoId() {
        @AssertThrows[IllegalStateException]({
            CloudEventBuilder<String>()
                .source("https://github.com/cloudevents/spec/pull")
                .eventType("com.github.pull_request.opened")
                .specversion("1.0")
                .build()
        })
    }

    @TestCase
    func build_withNoSource() {
        @AssertThrows[IllegalStateException]({
            CloudEventBuilder<String>()
                .id("A234-1234-1234")
                .eventType("com.github.pull_request.opened")
                .specversion("1.0")
                .build()
        })
    }

    @TestCase
    func build_withNoType() {
        @AssertThrows[IllegalStateException]({
            CloudEventBuilder<String>()
                .id("A234-1234-1234")
                .source("https://github.com/cloudevents/spec/pull")
                .specversion("1.0")
                .build()
        })
    }


}