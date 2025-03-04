package dapr_cangjie_sdk.actor

public enum ActorMethodContext {
    | ActorMethod(String)
    | Timer(String)
    | Reminder(String)
}