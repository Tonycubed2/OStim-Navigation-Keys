#include "ThreadStarter.h"

#include "NPCThreadStarter.h"
#include "PlayerThreadStarter.h"

#include "Core/Core.h"
#include "Core/ThreadManager.h"
#include "ActorProperties/ActorPropertyTable.h"

#include "Furniture/Furniture.h"
#include "GameAPI/Game.h"
#include "Util/VectorUtil.h"

namespace Threading {
    int startThread(ThreadStartParams& params) {
        if (params.actors.empty()) {
            return -1;
        }

        bool hasPlayer = false;
        // can't use an actual set because hash functions are weird with structs
        std::vector<GameAPI::GameActor> actorSet;

        for (GameAPI::GameActor actor : params.actors) {
            if (!isEligible(actor)) {
                std::string reason = "unknown";
                if (actor.isDisabled()) {
                    reason = "disabled";
                } else if (actor.isDeleted()) {
                    reason = "deleted";
                } else if (actor.isChild()) {
                    reason = "child";
                } else if (actor.isDead()) {
                    reason = "dead";
                } else if (ActorProperties::ActorPropertyTable::getActorType(actor) == "") {
                    reason = "actor type is empty";
                } else if (ThreadManager::GetSingleton()->findActor(actor)) {
                    reason = "already registered in an OStim thread";
                }
                logger::error("OStim eligibility reject: actor='{}' reason='{}'", actor.getName(), reason);
                GameAPI::Game::notification("OStim rejected " + actor.getName() + ": " + reason);
                return -1;
            }

            if (!actor.isLoaded()) {
                GameAPI::Game::notification("actor " + actor.getName() + " is not loaded");
                return -1;
            }

            if (VectorUtil::contains(actorSet, actor)) {
                GameAPI::Game::notification("duplicate actor in list: " + actor.getName());
                return -1;
            }
            actorSet.push_back(actor);

            hasPlayer |= actor.isPlayer();
        }

        std::vector<Trait::ActorCondition> conditions = Trait::ActorCondition::create(params.actors);
        if (!params.startingNodes.empty()) {
            bool fulfills = true;
            for (Graph::SequenceEntry& entry : params.startingNodes) {
                if (!entry.node->fulfilledBy(conditions)) {
                    logger::info("actor's dont fulfill requirements of scene {}", entry.node->scene_id);
                    fulfills = false;
                }
            }
            if (!fulfills) {
                params.startingNodes.clear();
            }
        }

        if (hasPlayer) {
            startPlayerThread(params);
            return 0;
        } else {
            return startNPCThread(params);
        }
    }
}