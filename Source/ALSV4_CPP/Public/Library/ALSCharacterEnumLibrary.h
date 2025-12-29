// Copyright:       Copyright (C) 2022 Doğa Can Yanıkoğlu
// Source Code:     https://github.com/dyanikoglu/ALS-Community


#pragma once

#include "ALSCharacterEnumLibrary.generated.h"

UENUM(BlueprintType, meta = (ScriptName = "ALS_Gait"))
enum class EALSGait : uint8
{
	Walking,
	Running,
	Sprinting
};
