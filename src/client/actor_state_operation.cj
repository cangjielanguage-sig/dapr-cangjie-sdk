package dapr_cangjie_sdk.client

import hongtools.macros.*

public const metadataKeyTtlInSeconds = "ttlInSeconds"

@HTSerializable
public class ActorStateOperationRequest {
    public ActorStateOperationRequest(
        public var key: String,
        public var value: DataModel,
        public var metadata: ?HashMap<String, String>
    ) {}
}

@HTSerializable
public class ActorStateOperation {
    public ActorStateOperation(
        public var operation: String,
        public var request: ActorStateOperationRequest
    ) {}
}