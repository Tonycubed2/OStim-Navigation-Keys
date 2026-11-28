#pragma once

namespace ArrowOverride
{
    enum Direction : int
    {
        Up = 0,
        Down = 1,
        Left = 2,
        Right = 3
    };

    void SetEnabled(bool a_enabled);
    bool IsEnabled();

    void SyncFromMCM();

    void SetArrowKey(int a_direction, int a_key);
    int GetArrowKey(int a_direction);

    int GetMCMArrowKey(int a_direction);
    int GetEffectiveArrowKey(int a_direction);
}