package dapr_cangjie_sdk.test.client.exception

import dapr_cangjie_sdk.client.exception.*

import std.unittest.*
import std.unittest.testmacro.*
import serialization.serialization.*

@Test
class TestDaprException {
    @TestCase
    func message_get() {
        @Assert(
            DaprException("ERR_DAPR", "msg").message,
            "Dapr exception: error code ERR_DAPR, message: msg"
        )
    }

    @TestCase
    func serialize() {
        let dm = DaprException("ERR_DAPR", "msg").serialize()
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ =>
                @Assert(false)
                return
        }

        @Assert(
            String.deserialize(dms.get("errorCode")),
            "ERR_DAPR"
        )
        @Assert(
            String.deserialize(dms.get("message")),
            "msg"
        )
    }

    @TestCase
    func deserialize() {
        let dms = DataModelStruct()
            .add(field<String>("errorCode", "ERR_DAPR"))
            .add(field<String>("message", "msg"))
        let e = DaprException.deserialize(dms)
        @Assert(e.errorCode, "ERR_DAPR")
        @Assert(e.msg, "msg")
    }

    @TestCase
    func deserialize_throwException() {
        let dms = DataModelStruct()
            .add(field<String>("errorCode1", "ERR_DAPR"))
            .add(field<String>("message", "msg"))

        @AssertThrows(DaprException.deserialize(dms))

        @AssertThrows(DaprException.deserialize("".serialize()))
    }
}