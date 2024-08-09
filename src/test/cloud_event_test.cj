package dapr_cangjie_sdk.test

import dapr_cangjie_sdk.*

import std.unittest.*
import std.unittest.testmacro.*
import std.time.*
import serialization.serialization.*
import encoding.json.*

class TestData <: Serializable<TestData> & Equatable<TestData> {
    TestData(
        public var id: Int32,
        public var name: String
    ) {

    }

    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field<Int32>("id", id))
            .add(field<String>("name", name))
    }

    public static func deserialize(dm: DataModel): TestData {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return TestData(
            Int32.deserialize(dms.get("id")),
            String.deserialize(dms.get("name"))
        )
    }

    public operator func ==(right: TestData): Bool {
        id == right.id &&
        name == right.name
    }

    public operator func !=(right: TestData): Bool {
        !(this == right)
    }
}
@Test
class TestCloudEvent {
    @TestCase
    func deserialize_withObjectData() {
        let content = """
        {
            "specversion" : "1.0",
            "type" : "com.github.pull_request.opened",
            "source" : "https://github.com/cloudevents/spec/pull",
            "subject" : "123",
            "id" : "A234-1234-1234",
            "time" : "2018-04-05T17:31:00Z",
            "comexampleextension1" : "value",
            "comexampleothervalue" : 5,
            "datacontenttype" : "application/json",
            "data" : {"id": 1, "name": "hello world"},
            "pubsubname" : "mypubsubname",
            "topic" : "mytopic",
            "traceid" : "Z987-0987-0987",
            "traceparent" : "Z987-0987-0987",
            "tracestate" : ""
        }
        """
        let evt = CloudEvent<TestData>.deserialize(
            DataModel.fromJson(
                JsonValue.fromStr(content)
            )
        )
        @Assert(evt.specversion, "1.0")
        @Assert(evt.eventType, "com.github.pull_request.opened")
        @Assert(evt.source, "https://github.com/cloudevents/spec/pull")
        @Assert(evt.subject, "123")
        @Assert(evt.id, "A234-1234-1234")
        @Assert(evt.time,
            DateTime.parse("2018-04-05T17:31:00Z", DateTimeFormat.RFC3339))
        @Assert(evt.datacontenttype, "application/json")
        @Assert(evt.data.getOrThrow().id, 1)
        @Assert(evt.data.getOrThrow().name, "hello world")
        @Assert(evt.pubsubname, "mypubsubname")
        @Assert(evt.topic, "mytopic")
        @Assert(evt.traceid, "Z987-0987-0987")
        @Assert(evt.traceparent, "Z987-0987-0987")
        @Assert(evt.tracestate, "")
    }

    @TestCase
    func deserialize_withNoneData() {
        let content = """
        {
            "specversion" : "1.0",
            "type" : "com.github.pull_request.opened",
            "source" : "https://github.com/cloudevents/spec/pull",
            "subject" : "123",
            "id" : "A234-1234-1234",
            "time" : "2018-04-05T17:31:00Z",
            "comexampleextension1" : "value",
            "comexampleothervalue" : 5,
            "datacontenttype" : "application/json",
            "pubsubname" : "mypubsubname",
            "topic" : "mytopic",
            "traceid" : "Z987-0987-0987",
            "traceparent" : "Z987-0987-0987",
            "tracestate" : ""
        }
        """
        let evt = CloudEvent<TestData>.deserialize(
            DataModel.fromJson(
                JsonValue.fromStr(content)
            )
        )
        @Assert(evt.specversion, "1.0")
        @Assert(evt.eventType, "com.github.pull_request.opened")
        @Assert(evt.source, "https://github.com/cloudevents/spec/pull")
        @Assert(evt.subject, "123")
        @Assert(evt.id, "A234-1234-1234")
        @Assert(evt.time,
            DateTime.parse("2018-04-05T17:31:00Z", DateTimeFormat.RFC3339))
        @Assert(evt.datacontenttype, "application/json")
        @Assert(evt.data.isNone())
        @Assert(evt.pubsubname, "mypubsubname")
        @Assert(evt.topic, "mytopic")
        @Assert(evt.traceid, "Z987-0987-0987")
        @Assert(evt.traceparent, "Z987-0987-0987")
        @Assert(evt.tracestate, "")
    }

    @TestCase
    func deserialize_withNumberData() {
        let content = """
        {
            "specversion" : "1.0",
            "type" : "com.github.pull_request.opened",
            "source" : "https://github.com/cloudevents/spec/pull",
            "subject" : "123",
            "id" : "A234-1234-1234",
            "time" : "2018-04-05T17:31:00Z",
            "data": 114,
            "comexampleextension1" : "value",
            "comexampleothervalue" : 5,
            "datacontenttype" : "application/json",
            "pubsubname" : "mypubsubname",
            "topic" : "mytopic",
            "traceid" : "Z987-0987-0987",
            "traceparent" : "Z987-0987-0987",
            "tracestate" : ""
        }
        """
        let evt = CloudEvent<Int32>.deserialize(
            DataModel.fromJson(
                JsonValue.fromStr(content)
            )
        )
        @Assert(evt.specversion, "1.0")
        @Assert(evt.eventType, "com.github.pull_request.opened")
        @Assert(evt.source, "https://github.com/cloudevents/spec/pull")
        @Assert(evt.subject, "123")
        @Assert(evt.id, "A234-1234-1234")
        @Assert(evt.time,
            DateTime.parse("2018-04-05T17:31:00Z", DateTimeFormat.RFC3339))
        @Assert(evt.datacontenttype, "application/json")
        @Assert(evt.data.getOrThrow(), 114)
        @Assert(evt.pubsubname, "mypubsubname")
        @Assert(evt.topic, "mytopic")
        @Assert(evt.traceid, "Z987-0987-0987")
        @Assert(evt.traceparent, "Z987-0987-0987")
        @Assert(evt.tracestate, "")
    }

    @TestCase
    func deserialize_withBinaryData() {
        let content = """
        {
            "specversion" : "1.0",
            "type" : "com.github.pull_request.opened",
            "source" : "https://github.com/cloudevents/spec/pull",
            "subject" : "123",
            "id" : "A234-1234-1234",
            "time" : "2018-04-05T17:31:00Z",
            "data_base64": "AQI=",
            "comexampleextension1" : "value",
            "comexampleothervalue" : 5,
            "datacontenttype" : "application/octet-stream",
            "pubsubname" : "mypubsubname",
            "topic" : "mytopic",
            "traceid" : "Z987-0987-0987",
            "traceparent" : "Z987-0987-0987",
            "tracestate" : ""
        }
        """
        let evt = CloudEvent<Int32>.deserialize(
            DataModel.fromJson(
                JsonValue.fromStr(content)
            )
        )
        @Assert(evt.specversion, "1.0")
        @Assert(evt.eventType, "com.github.pull_request.opened")
        @Assert(evt.source, "https://github.com/cloudevents/spec/pull")
        @Assert(evt.subject, "123")
        @Assert(evt.id, "A234-1234-1234")
        @Assert(evt.time,
            DateTime.parse("2018-04-05T17:31:00Z", DateTimeFormat.RFC3339))
        @Assert(evt.datacontenttype, "application/octet-stream")
        @Assert(evt.binaryData, Array<Byte>([1, 2]))
        @Assert(evt.pubsubname, "mypubsubname")
        @Assert(evt.topic, "mytopic")
        @Assert(evt.traceid, "Z987-0987-0987")
        @Assert(evt.traceparent, "Z987-0987-0987")
        @Assert(evt.tracestate, "")
    }

    @TestCase
    func serialize() {
        let testData = TestData(114, "test")
        var now = DateTime.now()
        now = now.addNanoseconds(-now.nanosecond)

        let event = CloudEventBuilder<TestData>()
            .specversion("1.0")
            .eventType("com.github.pull_request.opened")
            .source("https://github.com/cloudevents/spec/pull")
            .subject("1234")
            .id("A234-1234-1234")
            .time(now)
            .data(testData)
            .datacontenttype("application/json")
            .pubsubname("mypubsubname")
            .topic("mytopic")
            .traceid("Z987-0987-0987")
            .traceparent("Z987-0987-0987")
            .tracestate("4567")
            .build()

        let serialized = CloudEvent<TestData>.deserialize(
            event.serialize()
        )
        @Assert(serialized, event)
    }
}