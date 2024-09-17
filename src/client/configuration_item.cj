package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class ConfigurationItem {
    public ConfigurationItem(
        public var value: String,
        public var version: String
    ) {}
}