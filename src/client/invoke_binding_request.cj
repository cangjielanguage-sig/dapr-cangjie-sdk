package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
internal class InvokeBindingRequest {
    public InvokeBindingRequest(
        public let data: DataModel,
        public let metadata: HashMap<String, String>,
        public let operation: String
    ) {}
}