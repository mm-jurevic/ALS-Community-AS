#pragma once

#include "ALSGaitEnum.generated.h"

UENUM(BlueprintType, meta = (ScriptName = "ALS_Gait"))
enum class EALSGait : uint8 {
	Walking,
	Running,
	Sprinting
};
