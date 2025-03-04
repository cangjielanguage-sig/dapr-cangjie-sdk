macro package dapr_cangjie_sdk.actor.macros

public macro ActorMethod(input: Tokens): Tokens {
    assertParentContext("Actor")
    let funcDecl = FuncDecl(input)
    setItem(ActorMethodNameKey, funcDecl.identifier.value)
    setItem(ActorMethodFuncKey, funcDecl.identifier.value)
    input
}

public macro ActorMethod(attr: Tokens, input: Tokens): Tokens {
    assertParentContext("Actor")
    let funcDecl = FuncDecl(input)
    setItem(ActorMethodNameKey, attr.toString())
    setItem(ActorMethodFuncKey, funcDecl.identifier.value)
    input
}