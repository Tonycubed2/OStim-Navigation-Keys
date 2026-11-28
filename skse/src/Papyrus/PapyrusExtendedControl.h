#pragma once

#include "Util/ArrowOverride.h"

namespace PapyrusExtendedControl
{
    using VM = RE::BSScript::IVirtualMachine;

    void SetArrowTakeoverEnabled(RE::StaticFunctionTag*, bool a_enabled)
    {
        ArrowOverride::SetEnabled(a_enabled);
    }

    bool GetArrowTakeoverEnabled(RE::StaticFunctionTag*)
    {
        return ArrowOverride::IsEnabled();
    }

    void SyncArrowKeysFromMCM(RE::StaticFunctionTag*)
    {
        ArrowOverride::SyncFromMCM();
    }

    void SetArrowKey(RE::StaticFunctionTag*, int a_direction, int a_key)
    {
        ArrowOverride::SetArrowKey(a_direction, a_key);
    }

    int GetArrowKey(RE::StaticFunctionTag*, int a_direction)
    {
        return ArrowOverride::GetArrowKey(a_direction);
    }

    int GetMCMArrowKey(RE::StaticFunctionTag*, int a_direction)
    {
        return ArrowOverride::GetMCMArrowKey(a_direction);
    }

    int GetLiveArrowKey(RE::StaticFunctionTag*, int a_direction)
    {
        return ArrowOverride::GetEffectiveArrowKey(a_direction);
    }

    bool Bind(VM* a_vm)
    {
        const auto obj = "OControlExt"sv;

        BIND(SetArrowTakeoverEnabled);
        BIND(GetArrowTakeoverEnabled);
        BIND(SyncArrowKeysFromMCM);
        BIND(SetArrowKey);
        BIND(GetArrowKey);
        BIND(GetMCMArrowKey);
        BIND(GetLiveArrowKey);

        return true;
    }
}