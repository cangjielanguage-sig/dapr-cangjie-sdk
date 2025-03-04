package dapr_cangjie_sdk.actor

public type ActorMethodFunc = (DataModel) -> DataModel
public type ActorReminderFunc = (ActorReminder) -> Unit
public type ActorTimerFunc = (DataModel) -> Unit

public abstract class AbstractActor {
    protected let actorMethods = HashMap<String, ActorMethodFunc>()
    protected let actorTimers = HashMap<String, ActorTimerFunc>()
    protected let actorReminders = HashMap<String, ActorReminderFunc>()
    protected let stateManager: ActorStateManager
    protected AbstractActor(
        private let runtimeContext: ActorRuntimeContext,
        protected let id: String
    ) {
        stateManager = ActorStateManager(
            runtimeContext.stateProvider,
            runtimeContext.actorType,
            id
        )
    }

    protected func invokeMethod(name: String, arg: DataModel): DataModel {
        let method = actorMethods.get(name).getOrThrow{ =>
            IllegalArgumentException("invalid method name '${name}'")
        }

        return method(arg)
    }

    protected func invokeReminder(name: String, arg: ActorReminder): Unit {
        let reminder = actorReminders.get(name).getOrThrow{ =>
            IllegalArgumentException("invalid reminder name '${name}'")
        }

        reminder(arg)
    }

    protected func invokeTimer(callback: String, arg: DataModel): Unit {
        let timer = actorTimers.get(callback).getOrThrow{ =>
            IllegalArgumentException("invalid timer callback '${callback}'")
        }

        timer(arg)
    }

    protected func saveState(): Unit {
        stateManager.save()
    }

    protected func resetState(): Unit {
        stateManager.clear()
    }

    internal func onActivateInternal(): Unit {
        onRegisterMethodsInternal()
        resetState()
        onActivate()
    }

    internal func onDeactivateInternal(): Unit {
        resetState()
        onDeactivate()
    }

    internal func onPreActorMethodInternal(context: ActorMethodContext): Unit {
        onPreActorMethod(context)
    }

    internal func onPostActorMethodInternal(context: ActorMethodContext): Unit {
        onPostActorMethod(context)
        saveState()
    }

    protected func registerMethodInternal(name: String, method: () -> Unit): Unit {
        actorMethods.add(name, { _ => 
            method()
            return DataModelNull()
        }) 
    }

    protected func registerMethodInternal<TA>(
        name: String, method: (TA) -> Unit
    ): Unit where TA <: Serializable<TA> {
        actorMethods.add(name, { dm => 
            method(TA.deserialize(dm))
            return DataModelNull()
        }) 
    }

    protected func registerMethodInternal<TR>(
        name: String, method: () -> TR
    ): Unit where TR <: Serializable<TR> {
        actorMethods.add(name, { _ => 
            return method().serialize()
        }) 
    }

    protected func registerMethodInternal<TA, TR>(
        name: String, method: (TA) -> TR
    ): Unit where TA <: Serializable<TA>, TR <: Serializable<TR> {
        actorMethods.add(name, { dm => 
            return method(TA.deserialize(dm)).serialize()
        }) 
    }

    protected func registerTimerInternal(callback: String, method: () -> Unit): Unit {
        actorTimers.add(callback, { _ => method() })
    }

    protected func registerTimerInternal<T>(
        callback: String, method: (T) -> Unit
    ): Unit where T <: Serializable<T> {
        actorTimers.add(callback, { dm => method(T.deserialize(dm)) })
    }

    protected func registerReminderInternal(name: String, method: () -> Unit): Unit {
        actorReminders.add(name, { _ => method() })
    }

    protected func registerReminderInternal(
        name: String, method: (ActorReminder) -> Unit
    ): Unit {
        actorReminders.add(name, { reminder =>
            method(reminder)
        })
    }

    protected func registerReminderInternal<T>(
        name: String, method: (T) -> Unit
    ): Unit where T <: Serializable<T> {
        actorReminders.add(name, { reminder =>
            method(T.deserialize(reminder.data))
        })
    }


    protected func onRegisterMethodsInternal(): Unit

    protected open func onActivate(): Unit {}
    protected open func onDeactivate(): Unit {}
    protected open func onPreActorMethod(_: ActorMethodContext): Unit {}
    protected open func onPostActorMethod(_: ActorMethodContext): Unit {}
}

