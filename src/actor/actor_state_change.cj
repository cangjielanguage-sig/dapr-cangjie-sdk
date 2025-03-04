package dapr_cangjie_sdk.actor

internal enum ActorStateChange {
    | Upsert(String, DataModel)
    | Delete(String)
}