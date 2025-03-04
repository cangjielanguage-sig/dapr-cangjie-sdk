macro package dapr_cangjie_sdk.actor.macros

public macro ActorTimerCallback(input: Tokens): Tokens {
    assertParentContext("Actor")
    let funcDecl = FuncDecl(input)
    setItem(ActorTimerCallbackNameKey, funcDecl.identifier.value)
    setItem(ActorTimerCallbackFuncKey, funcDecl.identifier.value)
    input
}

public macro ActorTimerCallback(attr: Tokens, input: Tokens): Tokens {
    assertParentContext("Actor")
    let funcDecl = FuncDecl(input)
    setItem(ActorTimerCallbackNameKey, attr.toString())
    setItem(ActorTimerCallbackFuncKey, funcDecl.identifier.value)
    input
}