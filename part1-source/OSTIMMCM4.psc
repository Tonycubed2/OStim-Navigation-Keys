ScriptName OSTIMMCM4 Extends SKI_ConfigBase

OsexIntegrationMain Property Main Auto

String[] ModifierOptions

; =========================================
; PATCH-OWNED MAIN NAVIGATION KEYS
; copied from Main once, then handled here
; =========================================

Int NavUpKey = 0
Int NavDownKey = 0
Int NavLeftKey = 0
Int NavRightKey = 0
Int NavToggleKey = 0
Int NavYesKey = 0
Int NavEndKey = 0

Int ModUpIndex = 0
Int ModDownIndex = 0
Int ModLeftIndex = 0
Int ModRightIndex = 0
Int ModToggleIndex = 0
Int ModYesIndex = 0
Int ModEndIndex = 0

Int OID_KeyUp
Int OID_KeyDown
Int OID_KeyLeft
Int OID_KeyRight
Int OID_KeyToggle
Int OID_KeyYes
Int OID_KeyEnd
Int OID_ResetAll

Int OID_ModUp
Int OID_ModDown
Int OID_ModLeft
Int OID_ModRight
Int OID_ModToggle
Int OID_ModYes
Int OID_ModEnd

; =========================================
; PAGE 2 - ARROW KEYS
; =========================================

Int ArrowUpKey = 200
Int ArrowDownKey = 208
Int ArrowLeftKey = 203
Int ArrowRightKey = 205

Int ArrowUpModifierIndex = 0
Int ArrowDownModifierIndex = 0
Int ArrowLeftModifierIndex = 0
Int ArrowRightModifierIndex = 0

Int OID_ArrowKeyUp
Int OID_ArrowKeyDown
Int OID_ArrowKeyLeft
Int OID_ArrowKeyRight
Int OID_ArrowResetAll

Int OID_ArrowModUp
Int OID_ArrowModDown
Int OID_ArrowModLeft
Int OID_ArrowModRight

; =========================================
; NATIVE OSETTINGS KEY HOOKUP
; disable DLL-side nav listener for non-arrow controls
; arrow controls are now rerouted through OControlExt
; =========================================

Bool NativeNavSettingsFound = False

Int NativeUpPage = -1
Int NativeUpGroup = -1
Int NativeUpSetting = -1

Int NativeDownPage = -1
Int NativeDownGroup = -1
Int NativeDownSetting = -1

Int NativeLeftPage = -1
Int NativeLeftGroup = -1
Int NativeLeftSetting = -1

Int NativeRightPage = -1
Int NativeRightGroup = -1
Int NativeRightSetting = -1

Int NativeYesPage = -1
Int NativeYesGroup = -1
Int NativeYesSetting = -1

Int NativeEndPage = -1
Int NativeEndGroup = -1
Int NativeEndSetting = -1

Int NativeTogglePage = -1
Int NativeToggleGroup = -1
Int NativeToggleSetting = -1


; =========================================
; INIT / VERSIONING
; =========================================

Function InitData()
	If ModifierOptions == None
		ModifierOptions = New String[4]
		ModifierOptions[0] = "None"
		ModifierOptions[1] = "Alt"
		ModifierOptions[2] = "Shift"
		ModifierOptions[3] = "Ctrl"
	EndIf
EndFunction


Function InitPages()
	Pages = New String[2]
	Pages[0] = "OStim Navigation Keys"
	Pages[1] = "Arrow Keys"
EndFunction


Function InitManagedKeysFromMain()
	If Main == None
		Return
	EndIf

	If NavUpKey == 0
		NavUpKey = Main.KeyUp
	EndIf
	If NavDownKey == 0
		NavDownKey = Main.KeyDown
	EndIf
	If NavLeftKey == 0
		NavLeftKey = Main.KeyLeft
	EndIf
	If NavRightKey == 0
		NavRightKey = Main.KeyRight
	EndIf
	If NavToggleKey == 0
		NavToggleKey = Main.KeyToggle
	EndIf
	If NavYesKey == 0
		NavYesKey = Main.KeyYes
	EndIf
	If NavEndKey == 0
		NavEndKey = Main.KeyEnd
	EndIf
EndFunction


; Toggle, Yes and End: with no modifier, OStim's DLL handles the key itself.
; With a modifier, this script handles it and OStim's own key is set to 0,
; so one press never triggers the action twice.
Int Function NativeKeyFor(Int keyCode, Int modifierIndex)
	If modifierIndex != 0
		Return 0
	EndIf
	Return keyCode
EndFunction


Function SuppressMainKeys()
	If Main == None
		Return
	EndIf

	; Suppress ONLY arrow navigation keys.
	Main.KeyUp = 0
	Main.KeyDown = 0
	Main.KeyLeft = 0
	Main.KeyRight = 0

	Main.KeyToggle = NativeKeyFor(NavToggleKey, ModToggleIndex)
	Main.KeyYes = NativeKeyFor(NavYesKey, ModYesIndex)
	Main.KeyEnd = NativeKeyFor(NavEndKey, ModEndIndex)
EndFunction


Event OnConfigInit()
	InitPages()
	ModName = "OStim Navigation Enhanced"
	InitData()
	InitManagedKeysFromMain()
	DiscoverNativeNavSettings()
	SuppressMainKeys()
	SyncNativeNavKeys()
	RegisterAllManagedKeys()
	PushArrowOverridesToDLL()
EndEvent


Int Function GetVersion()
	Return 3
EndFunction


Event OnGameReload()
	Parent.OnGameReload()
	InitData()
	InitPages()
	InitManagedKeysFromMain()
	DiscoverNativeNavSettings()
	SuppressMainKeys()
	SyncNativeNavKeys()
	RegisterAllManagedKeys()
	PushArrowOverridesToDLL()
EndEvent


; =========================================
; HELPERS
; =========================================

String Function ModifierName(Int idx)
	If idx == 1
		Return "Alt"
	ElseIf idx == 2
		Return "Shift"
	ElseIf idx == 3
		Return "Ctrl"
	EndIf
	Return "None"
EndFunction


Int Function ModifierIndexToKeyCode(Int idx)
	If idx == 1
		Return 56 ; Left Alt
	ElseIf idx == 2
		Return 42 ; Left Shift
	ElseIf idx == 3
		Return 29 ; Left Ctrl
	EndIf
	Return 0
EndFunction


Bool Function ModifierSatisfied(Int idx)
	If idx == 0
		Return True
	EndIf
	Return Input.IsKeyPressed(ModifierIndexToKeyCode(idx))
EndFunction


Function RegisterManagedKey(Int keyCode)
	If keyCode != 0
		RegisterForKey(keyCode)
	EndIf
EndFunction


Function UnregisterManagedKey(Int keyCode)
	If keyCode != 0
		UnregisterForKey(keyCode)
	EndIf
EndFunction


Function RegisterAllManagedKeys()
	RegisterManagedKey(NavUpKey)
	RegisterManagedKey(NavDownKey)
	RegisterManagedKey(NavLeftKey)
	RegisterManagedKey(NavRightKey)
	RegisterManagedKey(NavToggleKey)
	RegisterManagedKey(NavYesKey)
	RegisterManagedKey(NavEndKey)

	RegisterManagedKey(ArrowUpKey)
	RegisterManagedKey(ArrowDownKey)
	RegisterManagedKey(ArrowLeftKey)
	RegisterManagedKey(ArrowRightKey)
EndFunction


; =========================================
; DLL ARROW OVERRIDE BACKEND
; no change to MCM layout, only runtime arrow routing
; 0=Up 1=Down 2=Left 3=Right
; if an arrow has a modifier, Papyrus handles it and DLL gets 0
; if an arrow has no modifier, DLL handles it directly
; =========================================

Function PushArrowOverridesToDLL()
	Int dllUpKey = ArrowUpKey
	Int dllDownKey = ArrowDownKey
	Int dllLeftKey = ArrowLeftKey
	Int dllRightKey = ArrowRightKey

	If ArrowUpModifierIndex != 0
		dllUpKey = 0
	EndIf
	If ArrowDownModifierIndex != 0
		dllDownKey = 0
	EndIf
	If ArrowLeftModifierIndex != 0
		dllLeftKey = 0
	EndIf
	If ArrowRightModifierIndex != 0
		dllRightKey = 0
	EndIf

	OControlExt.SetArrowTakeoverEnabled(False)
	OControlExt.SyncArrowKeysFromMCM()

	OControlExt.SetArrowKey(0, dllUpKey)
	OControlExt.SetArrowKey(1, dllDownKey)
	OControlExt.SetArrowKey(2, dllLeftKey)
	OControlExt.SetArrowKey(3, dllRightKey)

	OControlExt.SetArrowTakeoverEnabled(True)

	Int takeover = 0
	Int storedUp = -1
	Int liveUp = -1

	If OControlExt.GetArrowTakeoverEnabled()
		takeover = 1
	EndIf

	storedUp = OControlExt.GetArrowKey(0)
	liveUp = OControlExt.GetLiveArrowKey(0)

	
EndFunction

; =========================================
; OSETTINGS DISCOVERY / NATIVE DISABLE
; =========================================

Function FindNativeSettingByName(String wantedName, Int settingPageRef, Int settingGroupRef, Int settingIndexRef)
EndFunction


Bool Function ResolveSetting(String wantedName, Int which)
	Int pageCount = OSettings.GetSettingPageCount()
	Int p = 0
	While p < pageCount
		Int groupCount = OSettings.GetSettingGroupCount(p)
		Int g = 0
		While g < groupCount
			Int settingCount = OSettings.GetSettingCount(p, g)
			Int s = 0
			While s < settingCount
				String currentName = OSettings.GetSettingName(p, g, s)
				If currentName == wantedName
					If which == 0
						NativeUpPage = p
						NativeUpGroup = g
						NativeUpSetting = s
					ElseIf which == 1
						NativeDownPage = p
						NativeDownGroup = g
						NativeDownSetting = s
					ElseIf which == 2
						NativeLeftPage = p
						NativeLeftGroup = g
						NativeLeftSetting = s
					ElseIf which == 3
						NativeRightPage = p
						NativeRightGroup = g
						NativeRightSetting = s
					ElseIf which == 4
						NativeYesPage = p
						NativeYesGroup = g
						NativeYesSetting = s
					ElseIf which == 5
						NativeEndPage = p
						NativeEndGroup = g
						NativeEndSetting = s
					ElseIf which == 6
						NativeTogglePage = p
						NativeToggleGroup = g
						NativeToggleSetting = s
					EndIf
					Return True
				EndIf
				s += 1
			EndWhile
			g += 1
		EndWhile
		p += 1
	EndWhile

	Return False
EndFunction


Function DiscoverNativeNavSettings()
	If NativeNavSettingsFound
		Return
	EndIf

	Bool foundUp = ResolveSetting("SetOsaUpKey", 0)
	Bool foundDown = ResolveSetting("SetOsaDownKey", 1)
	Bool foundLeft = ResolveSetting("SetOsaLeftKey", 2)
	Bool foundRight = ResolveSetting("SetOsaRightKey", 3)
	Bool foundYes = ResolveSetting("SetOsaYesKey", 4)
	Bool foundEnd = ResolveSetting("SetOsaEndKey", 5)
	Bool foundToggle = ResolveSetting("SetOsaTogKey", 6)

	If foundUp && foundDown && foundLeft && foundRight && foundYes && foundEnd && foundToggle
		NativeNavSettingsFound = True
	EndIf
EndFunction


Function SyncNativeNavKeys()
	If !NativeNavSettingsFound
		Return
	EndIf

	; Disable ONLY native arrow keys.
	OSettings.SetSettingKey(NativeUpPage, NativeUpGroup, NativeUpSetting, 0)
	OSettings.SetSettingKey(NativeDownPage, NativeDownGroup, NativeDownSetting, 0)
	OSettings.SetSettingKey(NativeLeftPage, NativeLeftGroup, NativeLeftSetting, 0)
	OSettings.SetSettingKey(NativeRightPage, NativeRightGroup, NativeRightSetting, 0)

	; Non-arrow controls: OStim's DLL owns them unless a modifier is set.
	OSettings.SetSettingKey(NativeYesPage, NativeYesGroup, NativeYesSetting, NativeKeyFor(NavYesKey, ModYesIndex))
	OSettings.SetSettingKey(NativeEndPage, NativeEndGroup, NativeEndSetting, NativeKeyFor(NavEndKey, ModEndIndex))
	OSettings.SetSettingKey(NativeTogglePage, NativeToggleGroup, NativeToggleSetting, NativeKeyFor(NavToggleKey, ModToggleIndex))
EndFunction


; =========================================
; PAGE BUILDING
; =========================================

Event OnPageReset(String Page)
	InitData()
	InitManagedKeysFromMain()
	DiscoverNativeNavSettings()
	SuppressMainKeys()
	SyncNativeNavKeys()
	PushArrowOverridesToDLL()

	If Main == None
		SetCursorFillMode(TOP_TO_BOTTOM)
		SetCursorPosition(0)
		AddHeaderOption("ERROR")
		AddTextOption("Main property not filled", "")
		Return
	EndIf

	If Page == "" || Page == "OStim Navigation Keys"
		BuildMainNavigationPage()
	ElseIf Page == "Arrow Keys"
		BuildArrowKeysPage()
	EndIf
EndEvent


Function BuildMainNavigationPage()
	SetCursorFillMode(TOP_TO_BOTTOM)

	SetCursorPosition(0)
	AddHeaderOption("Navigation Keys")

	OID_KeyUp = AddKeyMapOption("Up Navigation", NavUpKey)
	OID_KeyDown = AddKeyMapOption("Down Navigation", NavDownKey)
	OID_KeyLeft = AddKeyMapOption("Left Navigation", NavLeftKey)
	OID_KeyRight = AddKeyMapOption("Right Navigation", NavRightKey)
	OID_KeyToggle = AddKeyMapOption("Toggle", NavToggleKey)
	OID_KeyYes = AddKeyMapOption("Yes", NavYesKey)
	OID_KeyEnd = AddKeyMapOption("End", NavEndKey)

	AddEmptyOption()
	OID_ResetAll = AddTextOption("Reset All Keys & Modifiers", "")

	SetCursorPosition(1)
	AddHeaderOption("Modifier Keys")

	OID_ModUp = AddSliderOption("Up Modifier", ModUpIndex, "{0}")
	OID_ModDown = AddSliderOption("Down Modifier", ModDownIndex, "{0}")
	OID_ModLeft = AddSliderOption("Left Modifier", ModLeftIndex, "{0}")
	OID_ModRight = AddSliderOption("Right Modifier", ModRightIndex, "{0}")
	OID_ModToggle = AddSliderOption("Toggle Modifier", ModToggleIndex, "{0}")
	OID_ModYes = AddSliderOption("Yes Modifier", ModYesIndex, "{0}")
	OID_ModEnd = AddSliderOption("End Modifier", ModEndIndex, "{0}")
EndFunction


Function BuildArrowKeysPage()
	SetCursorFillMode(TOP_TO_BOTTOM)

	SetCursorPosition(0)
	AddHeaderOption("Arrow Keys")

	OID_ArrowKeyUp = AddKeyMapOption("Up Arrow", ArrowUpKey)
	OID_ArrowKeyDown = AddKeyMapOption("Down Arrow", ArrowDownKey)
	OID_ArrowKeyLeft = AddKeyMapOption("Left Arrow", ArrowLeftKey)
	OID_ArrowKeyRight = AddKeyMapOption("Right Arrow", ArrowRightKey)

	AddEmptyOption()
	OID_ArrowResetAll = AddTextOption("Reset Arrow Keys & Modifiers", "")

	SetCursorPosition(1)
	AddHeaderOption("Arrow Modifiers")

	OID_ArrowModUp = AddSliderOption("Up Arrow Modifier", ArrowUpModifierIndex, "{0}")
	OID_ArrowModDown = AddSliderOption("Down Arrow Modifier", ArrowDownModifierIndex, "{0}")
	OID_ArrowModLeft = AddSliderOption("Left Arrow Modifier", ArrowLeftModifierIndex, "{0}")
	OID_ArrowModRight = AddSliderOption("Right Arrow Modifier", ArrowRightModifierIndex, "{0}")
EndFunction


; =========================================
; HIGHLIGHTS
; =========================================

Event OnOptionHighlight(Int Option)
	If Option == OID_KeyUp
		SetInfoText("Main navigation key for Up.")
	ElseIf Option == OID_KeyDown
		SetInfoText("Main navigation key for Down.")
	ElseIf Option == OID_KeyLeft
		SetInfoText("Main navigation key for Left.")
	ElseIf Option == OID_KeyRight
		SetInfoText("Main navigation key for Right.")
	ElseIf Option == OID_KeyToggle
		SetInfoText("Main navigation key for Toggle.")
	ElseIf Option == OID_KeyYes
		SetInfoText("Main navigation key for Yes.")
	ElseIf Option == OID_KeyEnd
		SetInfoText("Main navigation key for End.")
	ElseIf Option == OID_ResetAll
		SetInfoText("Reset main navigation modifiers to None.")
	ElseIf Option == OID_ArrowKeyUp
		SetInfoText("Arrow override key for Up.")
	ElseIf Option == OID_ArrowKeyDown
		SetInfoText("Arrow override key for Down.")
	ElseIf Option == OID_ArrowKeyLeft
		SetInfoText("Arrow override key for Left.")
	ElseIf Option == OID_ArrowKeyRight
		SetInfoText("Arrow override key for Right.")
	ElseIf Option == OID_ArrowResetAll
		SetInfoText("Reset arrow keys to defaults and arrow modifiers to None.")
	Else
		SetInfoText("0=None  1=Alt  2=Shift  3=Ctrl")
	EndIf
EndEvent


; =========================================
; SLIDERS
; =========================================

Event OnOptionSliderOpen(Int Option)
	If Option == OID_ModUp
		SetSliderDialogStartValue(ModUpIndex)
	ElseIf Option == OID_ModDown
		SetSliderDialogStartValue(ModDownIndex)
	ElseIf Option == OID_ModLeft
		SetSliderDialogStartValue(ModLeftIndex)
	ElseIf Option == OID_ModRight
		SetSliderDialogStartValue(ModRightIndex)
	ElseIf Option == OID_ModToggle
		SetSliderDialogStartValue(ModToggleIndex)
	ElseIf Option == OID_ModYes
		SetSliderDialogStartValue(ModYesIndex)
	ElseIf Option == OID_ModEnd
		SetSliderDialogStartValue(ModEndIndex)
	ElseIf Option == OID_ArrowModUp
		SetSliderDialogStartValue(ArrowUpModifierIndex)
	ElseIf Option == OID_ArrowModDown
		SetSliderDialogStartValue(ArrowDownModifierIndex)
	ElseIf Option == OID_ArrowModLeft
		SetSliderDialogStartValue(ArrowLeftModifierIndex)
	ElseIf Option == OID_ArrowModRight
		SetSliderDialogStartValue(ArrowRightModifierIndex)
	EndIf

	SetSliderDialogDefaultValue(0)
	SetSliderDialogRange(0, 3)
	SetSliderDialogInterval(1)
EndEvent


Event OnOptionSliderAccept(Int Option, Float Value)
	Int newIndex = Value as Int


	If Option == OID_ModUp
		ModUpIndex = newIndex
		SetSliderOptionValue(OID_ModUp, ModUpIndex, "{0}")

	ElseIf Option == OID_ModDown
		ModDownIndex = newIndex
		SetSliderOptionValue(OID_ModDown, ModDownIndex, "{0}")

	ElseIf Option == OID_ModLeft
		ModLeftIndex = newIndex
		SetSliderOptionValue(OID_ModLeft, ModLeftIndex, "{0}")

	ElseIf Option == OID_ModRight
		ModRightIndex = newIndex
		SetSliderOptionValue(OID_ModRight, ModRightIndex, "{0}")

	ElseIf Option == OID_ModToggle
		ModToggleIndex = newIndex
		SetSliderOptionValue(OID_ModToggle, ModToggleIndex, "{0}")

	ElseIf Option == OID_ModYes
		ModYesIndex = newIndex
		SetSliderOptionValue(OID_ModYes, ModYesIndex, "{0}")

	ElseIf Option == OID_ModEnd
		ModEndIndex = newIndex
		SetSliderOptionValue(OID_ModEnd, ModEndIndex, "{0}")

	ElseIf Option == OID_ArrowModUp
	ArrowUpModifierIndex = newIndex
	SetSliderOptionValue(OID_ArrowModUp, ArrowUpModifierIndex, "{0}")

	ElseIf Option == OID_ArrowModDown
		ArrowDownModifierIndex = newIndex
		SetSliderOptionValue(OID_ArrowModDown, ArrowDownModifierIndex, "{0}")

	ElseIf Option == OID_ArrowModLeft
		ArrowLeftModifierIndex = newIndex
		SetSliderOptionValue(OID_ArrowModLeft, ArrowLeftModifierIndex, "{0}")

	ElseIf Option == OID_ArrowModRight
		ArrowRightModifierIndex = newIndex
		SetSliderOptionValue(OID_ArrowModRight, ArrowRightModifierIndex, "{0}")
	EndIf

	SuppressMainKeys()
	SyncNativeNavKeys()
	PushArrowOverridesToDLL()
	ForcePageReset()
EndEvent


; =========================================
; KEYMAPS
; =========================================

Event OnOptionKeyMapChange(Int Option, Int KeyCode, String ConflictControl, String ConflictName)
	If Main == None
		Return
	EndIf

	If Option == OID_KeyUp
		UnregisterManagedKey(NavUpKey)
		NavUpKey = KeyCode
		RegisterManagedKey(NavUpKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_KeyDown
		UnregisterManagedKey(NavDownKey)
		NavDownKey = KeyCode
		RegisterManagedKey(NavDownKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_KeyLeft
		UnregisterManagedKey(NavLeftKey)
		NavLeftKey = KeyCode
		RegisterManagedKey(NavLeftKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_KeyRight
		UnregisterManagedKey(NavRightKey)
		NavRightKey = KeyCode
		RegisterManagedKey(NavRightKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_KeyToggle
		UnregisterManagedKey(NavToggleKey)
		NavToggleKey = KeyCode
		RegisterManagedKey(NavToggleKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_KeyYes
		UnregisterManagedKey(NavYesKey)
		NavYesKey = KeyCode
		RegisterManagedKey(NavYesKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_KeyEnd
		UnregisterManagedKey(NavEndKey)
		NavEndKey = KeyCode
		RegisterManagedKey(NavEndKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_ArrowKeyUp
		UnregisterManagedKey(ArrowUpKey)
		ArrowUpKey = KeyCode
		RegisterManagedKey(ArrowUpKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_ArrowKeyDown
		UnregisterManagedKey(ArrowDownKey)
		ArrowDownKey = KeyCode
		RegisterManagedKey(ArrowDownKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_ArrowKeyLeft
		UnregisterManagedKey(ArrowLeftKey)
		ArrowLeftKey = KeyCode
		RegisterManagedKey(ArrowLeftKey)
		SetKeyMapOptionValue(Option, KeyCode)

	ElseIf Option == OID_ArrowKeyRight
		UnregisterManagedKey(ArrowRightKey)
		ArrowRightKey = KeyCode
		RegisterManagedKey(ArrowRightKey)
		SetKeyMapOptionValue(Option, KeyCode)
	EndIf

	SuppressMainKeys()
	SyncNativeNavKeys()
	PushArrowOverridesToDLL()
EndEvent


; =========================================
; RESETS
; =========================================

Event OnOptionSelect(Int Option)
	If Option == OID_ResetAll
		ModUpIndex = 0
		ModDownIndex = 0
		ModLeftIndex = 0
		ModRightIndex = 0
		ModToggleIndex = 0
		ModYesIndex = 0
		ModEndIndex = 0

		SuppressMainKeys()
		SyncNativeNavKeys()
		PushArrowOverridesToDLL()
		ShowMessage("Main navigation modifiers reset.", False)
		ForcePageReset()

	ElseIf Option == OID_ArrowResetAll
		UnregisterManagedKey(ArrowUpKey)
		UnregisterManagedKey(ArrowDownKey)
		UnregisterManagedKey(ArrowLeftKey)
		UnregisterManagedKey(ArrowRightKey)

		ArrowUpKey = 200
		ArrowDownKey = 208
		ArrowLeftKey = 203
		ArrowRightKey = 205

		ArrowUpModifierIndex = 0
		ArrowDownModifierIndex = 0
		ArrowLeftModifierIndex = 0
		ArrowRightModifierIndex = 0

		RegisterManagedKey(ArrowUpKey)
		RegisterManagedKey(ArrowDownKey)
		RegisterManagedKey(ArrowLeftKey)
		RegisterManagedKey(ArrowRightKey)

		SyncNativeNavKeys()
		PushArrowOverridesToDLL()
		ShowMessage("Arrow keys and modifiers reset.", False)
		ForcePageReset()
	EndIf
EndEvent


; =========================================
; INPUT HANDLING
; PAGE 2 modifier cases stay in Papyrus.
; PAGE 2 no-modifier cases are handled by the DLL override layer.
; PAGE 1 remains Papyrus-owned.
; =========================================

Event OnKeyDown(Int KeyCode)
	If !OThread.IsRunning(0)
		Return
	EndIf

	; =====================================
	; PAGE 2 ARROW KEYS ALWAYS TAKE PRIORITY
	; =====================================

	If KeyCode == ArrowUpKey
		If ArrowUpModifierIndex == 0
			; no-modifier arrow case is DLL-owned now
			Return
		Else
			If ModifierSatisfied(ArrowUpModifierIndex)
				OSANative.Control(0, 0)
			EndIf
			Return
		EndIf
	EndIf

	If KeyCode == ArrowDownKey
		If ArrowDownModifierIndex == 0
			; no-modifier arrow case is DLL-owned now
			Return
		Else
			If ModifierSatisfied(ArrowDownModifierIndex)
				OSANative.Control(1, 0)
			EndIf
			Return
		EndIf
	EndIf

	If KeyCode == ArrowLeftKey
		If ArrowLeftModifierIndex == 0
			; no-modifier arrow case is DLL-owned now
			Return
		Else
			If ModifierSatisfied(ArrowLeftModifierIndex)
				OSANative.Control(2, 0)
			EndIf
			Return
		EndIf
	EndIf

	If KeyCode == ArrowRightKey
		If ArrowRightModifierIndex == 0
			; no-modifier arrow case is DLL-owned now
			Return
		Else
			If ModifierSatisfied(ArrowRightModifierIndex)
				OSANative.Control(3, 0)
			EndIf
			Return
		EndIf
	EndIf

	; =========================
	; PAGE 1 NAVIGATION FALLBACK
	; =========================

	If NavUpKey != 0 && KeyCode == NavUpKey
		If ModifierSatisfied(ModUpIndex)
			OSANative.Control(0, 0)
			Return
		EndIf
	EndIf

	If NavDownKey != 0 && KeyCode == NavDownKey
		If ModifierSatisfied(ModDownIndex)
			OSANative.Control(1, 0)
			Return
		EndIf
	EndIf

	If NavLeftKey != 0 && KeyCode == NavLeftKey
		If ModifierSatisfied(ModLeftIndex)
			OSANative.Control(2, 0)
			Return
		EndIf
	EndIf

	If NavRightKey != 0 && KeyCode == NavRightKey
		If ModifierSatisfied(ModRightIndex)
			OSANative.Control(3, 0)
			Return
		EndIf
	EndIf

	; Toggle, Yes and End without a modifier are handled by OStim's DLL.
	; Handling them here too made every press count twice.

	If NavToggleKey != 0 && KeyCode == NavToggleKey && ModToggleIndex != 0
		If ModifierSatisfied(ModToggleIndex)
			OSANative.Control(4, 0)
			Return
		EndIf
	EndIf

	If NavYesKey != 0 && KeyCode == NavYesKey && ModYesIndex != 0
		If ModifierSatisfied(ModYesIndex)
			OSANative.Control(5, 0)
			Return
		EndIf
	EndIf

	If NavEndKey != 0 && KeyCode == NavEndKey && ModEndIndex != 0
		If ModifierSatisfied(ModEndIndex)
			OThread.Stop(0)
			Return
		EndIf
	EndIf
EndEvent


Event OnConfigClose()
	SyncNativeNavKeys()
	PushArrowOverridesToDLL()
EndEvent


