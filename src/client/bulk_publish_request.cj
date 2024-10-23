package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
internal class BulkPublishRequest {
    public BulkPublishRequest(
        public var entryId: String,
        public var event: DataModel,
        public var contentType: String
    ) {}
}