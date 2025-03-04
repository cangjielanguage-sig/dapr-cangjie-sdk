macro package dapr_cangjie_sdk.actor.macros

public macro ActorReminder(input: Tokens): Tokens {
    assertParentContext("Actor")
    let funcDecl = FuncDecl(input)
    setItem(ActorReminderNameKey, funcDecl.identifier.value)
    setItem(ActorReminderFuncKey, funcDecl.identifier.value)
    input
}

public macro ActorReminder(attr: Tokens, input: Tokens): Tokens {
    assertParentContext("Actor")
    let funcDecl = FuncDecl(input)
    setItem(ActorReminderNameKey, attr.toString())
    setItem(ActorReminderFuncKey, funcDecl.identifier.value)
    input
}