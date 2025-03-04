package dapr_cangjie_sdk.actor

public class ActorManager {
    private let activeActors = HashMap<String, AbstractActor>()
    ActorManager(
        protected let actorRuntimeContext: ActorRuntimeContext
    ) {}

    private func getActor(id: String): AbstractActor {
        return activeActors.get(id).getOrThrow { =>
            IllegalArgumentException("could not find actor '${id}' of type '${actorRuntimeContext.actorType}'")
        }
    }

    internal func activateActor(id: String): Unit {
        if (activeActors.contains(id)) {
            return
        }
        let actor = actorRuntimeContext.actorFactory(actorRuntimeContext, id)
        activeActors[id] = actor
        actor.onActivateInternal()
    }

    internal func deactivateActor(id: String): Unit {
        activeActors.remove(id)
            .getOrThrow { => IllegalArgumentException("actor not found") }
            .onDeactivateInternal()
    }
    
    internal func invokeMethod(id: String, method: String, arg: DataModel): DataModel {
        let context = ActorMethodContext.ActorMethod(method)
        let actor = getActor(id)
        actor.onPreActorMethodInternal(context)
        let r = actor.invokeMethod(method, arg)
        actor.onPostActorMethodInternal(context)
        return r
    }

    internal func invokeReminder(id: String, reminderName: String, reminder: ActorReminder): Unit {
        let context = ActorMethodContext.Reminder(reminderName)
        let actor = getActor(id)
        actor.onPreActorMethodInternal(context)
        actor.invokeReminder(reminderName, reminder)
        actor.onPostActorMethodInternal(context)
    }

    internal func invokeTimer(id: String, timerName: String, timer: ActorTimer): Unit {
        let context = ActorMethodContext.Timer(timerName)
        let actor = getActor(id)
        actor.onPreActorMethodInternal(context)
        actor.invokeTimer(
            timer.callback.getOrDefault { => "" },
            timer.data
        )
        actor.onPostActorMethodInternal(context)
    }
}