#pragma once

#include "Components/SkeletalMeshComponent.h"

#include "SkeletalMeshComponentMixinLibrary.generated.h"

UCLASS(Meta = (ScriptMixin = "USkeletalMeshComponent"))
class UAngelscriptSkeletalMeshComponentMixinLibrary : public UObject {
	GENERATED_BODY()

public:
	UFUNCTION(ScriptCallable)
	static void SetRagdollAutonomousPoseLock(USkeletalMeshComponent* Mesh, const bool bEnable) {
		Mesh->bOnlyAllowAutonomousTickPose = bEnable;
	}
};
