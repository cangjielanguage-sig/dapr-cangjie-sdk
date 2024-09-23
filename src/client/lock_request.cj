package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class LockRequest {
    public LockRequest(
        public var resourceId: String,
        public var lockOwner: String,
        public var expiryInSeconds: Int
    ) {}
}