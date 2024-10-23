package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class FailedEntry {
    public FailedEntry(
        public var entryId: String,
        public var error: String
    ) {}
}

@HTSerializable
public class BulkPublishResponse {
    public BulkPublishResponse(
        public var failedEntries: Array<FailedEntry>
    ) {}
}