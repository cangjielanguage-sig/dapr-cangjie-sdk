package dapr_cangjie_sdk.test.util

import std.unittest.testmacro.*
import dapr_cangjie_sdk.util.randomUUID

@Test
class UuidTest {
    @TestCase
    func generate() {
        @Assert(randomUUID() != "")
        @Assert(randomUUID() != randomUUID())
    }
}