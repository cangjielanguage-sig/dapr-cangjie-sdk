package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class UnlockRequest {
    public UnlockRequest(
        public var resourceId: String,
        public var lockOwner: String
    ) {}
}