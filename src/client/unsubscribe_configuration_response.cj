package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class UnsubscribeConfigurationResponse {
    public UnsubscribeConfigurationResponse(
        public var ok: ?Bool,
        public var message: ?String
    ) {}
}