#include "Util/ArrowOverride.h"

#include <array>
#include <mutex>

#include "MCM/MCMTable.h"

namespace
{
    std::mutex g_arrowOverrideLock;
    bool g_arrowOverrideEnabled = false;
    bool g_arrowOverrideInitialized = false;
    std::array<int, 4> g_arrowOverrideKeys{};

    bool IsValidDirection(int a_direction)
    {
        return a_direction >= 0 && a_direction < 4;
    }

    int GetMCMArrowKeyUnlocked(int a_direction)
    {
        switch (a_direction) {
        case ArrowOverride::Up:
            return MCM::MCMTable::keyUp();
        case ArrowOverride::Down:
            return MCM::MCMTable::keyDown();
        case ArrowOverride::Left:
            return MCM::MCMTable::keyLeft();
        case ArrowOverride::Right:
            return MCM::MCMTable::keyRight();
        default:
            return -1;
        }
    }

    void InitializeFromMCMIfNeededUnlocked()
    {
        if (g_arrowOverrideInitialized) {
            return;
        }

        g_arrowOverrideKeys[ArrowOverride::Up] = MCM::MCMTable::keyUp();
        g_arrowOverrideKeys[ArrowOverride::Down] = MCM::MCMTable::keyDown();
        g_arrowOverrideKeys[ArrowOverride::Left] = MCM::MCMTable::keyLeft();
        g_arrowOverrideKeys[ArrowOverride::Right] = MCM::MCMTable::keyRight();

        g_arrowOverrideInitialized = true;
    }
}

namespace ArrowOverride
{
    void SetEnabled(bool a_enabled)
    {
        std::scoped_lock lock(g_arrowOverrideLock);
        InitializeFromMCMIfNeededUnlocked();
        g_arrowOverrideEnabled = a_enabled;
    }

    bool IsEnabled()
    {
        std::scoped_lock lock(g_arrowOverrideLock);
        return g_arrowOverrideEnabled;
    }

    void SyncFromMCM()
    {
        std::scoped_lock lock(g_arrowOverrideLock);

        g_arrowOverrideKeys[Up] = MCM::MCMTable::keyUp();
        g_arrowOverrideKeys[Down] = MCM::MCMTable::keyDown();
        g_arrowOverrideKeys[Left] = MCM::MCMTable::keyLeft();
        g_arrowOverrideKeys[Right] = MCM::MCMTable::keyRight();

        g_arrowOverrideInitialized = true;
    }

    void SetArrowKey(int a_direction, int a_key)
    {
        std::scoped_lock lock(g_arrowOverrideLock);
        InitializeFromMCMIfNeededUnlocked();

        if (!IsValidDirection(a_direction)) {
            return;
        }

        g_arrowOverrideKeys[a_direction] = a_key;
    }

    int GetArrowKey(int a_direction)
    {
        std::scoped_lock lock(g_arrowOverrideLock);
        InitializeFromMCMIfNeededUnlocked();

        if (!IsValidDirection(a_direction)) {
            return -1;
        }

        return g_arrowOverrideKeys[a_direction];
    }

    int GetMCMArrowKey(int a_direction)
    {
        std::scoped_lock lock(g_arrowOverrideLock);

        if (!IsValidDirection(a_direction)) {
            return -1;
        }

        return GetMCMArrowKeyUnlocked(a_direction);
    }

    int GetEffectiveArrowKey(int a_direction)
    {
        std::scoped_lock lock(g_arrowOverrideLock);

        if (!IsValidDirection(a_direction)) {
            return -1;
        }

        if (!g_arrowOverrideEnabled) {
            return GetMCMArrowKeyUnlocked(a_direction);
        }

        InitializeFromMCMIfNeededUnlocked();
        return g_arrowOverrideKeys[a_direction];
    }
}