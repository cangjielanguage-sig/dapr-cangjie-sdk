package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class LockResponse {
    public LockResponse(
        public var success: Bool
    ) {}
}