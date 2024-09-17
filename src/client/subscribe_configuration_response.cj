package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class SubscribeConfigurationResponse {
    public SubscribeConfigurationResponse(
        public var id: String
    ) {}
}