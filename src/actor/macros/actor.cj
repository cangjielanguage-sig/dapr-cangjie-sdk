macro package dapr_cangjie_sdk.actor.macros

import std.collection.*

public macro Actor(input: Tokens): Tokens {
    let classDecl = ClassDecl(input)

    let methods = getChildMessages("ActorMethod") |> map { msg =>
        let method = msg.getString(ActorMethodNameKey)
        let function = Token(TokenKind.IDENTIFIER, msg.getString(ActorMethodFuncKey))
        return quote(
            registerMethodInternal($(method), $(function))
        )
    }
    let reminders = getChildMessages("ActorReminder") |> map { msg =>
        let reminder = msg.getString(ActorReminderNameKey)
        let function = Token(TokenKind.IDENTIFIER, msg.getString(ActorReminderFuncKey))
        return quote(
            registerReminderInternal($(reminder), $(function))
        )
    }
    let timers = getChildMessages("ActorTimerCallback") |> map { msg =>
        let timer = msg.getString(ActorTimerCallbackNameKey)
        let function = Token(TokenKind.IDENTIFIER, msg.getString(ActorTimerCallbackFuncKey))
        return quote(
            registerTimerInternal($(timer), $(function))
        )
    }
    
    let registerFuncBody = methods |>
        concat(timers) |>
        concat(reminders) |>
        fold(Tokens()) { a, b => a + b }

    let registerFunc = quote(
        public func onRegisterMethodsInternal() {
            $(registerFuncBody)
        }
    )

    classDecl.body.decls.add(FuncDecl(registerFunc))
    return classDecl.toTokens()
}