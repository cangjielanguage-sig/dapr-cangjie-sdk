package dapr_cangjie_sdk.test.client

import std.unittest.testmacro.*

@Test
class QueryStateRequestTest {
    @TestCase
    func serialize() {
        let req = QueryStateRequest(
            EQ("a", "b"),
            [
                QueryStateSort(
                    "c",
                    ASC
                )
            ],
            QueryStatePage(
                10,
                None
            )
        )
        @Assert(
            req.serialize().toJson().toString(),
            '{"filter":{"EQ":{"a":"b"}},"sort":[{"key":"c","order":"ASC"}],"page":{"limit":10}}'
        )
    }
}

@Test
class QueryStateFilterTest {
    @TestCase
    func serializeSimple() {
        @Assert(
            EQ("k", "v").serialize().toJson().toString(),
            '{"EQ":{"k":"v"}}'
        )
        @Assert(
            NEQ("k", "v").serialize().toJson().toString(),
            '{"NEQ":{"k":"v"}}'
        )
        @Assert(
            GT("k", "v").serialize().toJson().toString(),
            '{"GT":{"k":"v"}}'
        )
        @Assert(
            GTE("k", "v").serialize().toJson().toString(),
            '{"GTE":{"k":"v"}}'
        )
        @Assert(
            LT("k", "v").serialize().toJson().toString(),
            '{"LT":{"k":"v"}}'
        )
        @Assert(
            LTE("k", "v").serialize().toJson().toString(),
            '{"LTE":{"k":"v"}}'
        )
        @Assert(
            IN("k", ["v1", "v2", "v3"]).serialize().toJson().toString(),
            '{"IN":{"k":["v1","v2","v3"]}}'
        )
    }

    @TestCase
    func serializeComplex() {
        @Assert(
            AND([
                OR([
                    EQ("k", "v1"),
                    EQ("k", "v2")
                ]),
                OR([
                    NEQ("k", "v3"),
                    LT("k", "v4")
                ]),
                IN("k", ["a", "b", "c"])
            ]).serialize().toJson().toString(),
            """
            {
                "AND": [
                    {
                        "OR": [
                            {"EQ": {"k": "v1"}},
                            {"EQ": {"k": "v2"}}
                        ]
                    }, {
                        "OR": [
                            {"NEQ": {"k": "v3"}},
                            {"LT": {"k": "v4"}}
                        ]
                    }, {
                        "IN": {
                            "k": ["a", "b", "c"]
                        }
                    }
                ]
            }
            """.replace("\n","").replace(" ", "")
        )
    }
}