/**
 * Character footstep anim notify
 */
class FootstepNotify : UAnimNotify {

    const FName NAME_FootstepType("FootstepType");
    const FName NAME_Foot_R("Foot_R");

    // ---------------- Properties ------------------------

    UPROPERTY(Category = "Socket") FName FootSocketName = NAME_Foot_R;

    UPROPERTY(Category = "Trace") ETraceTypeQuery TraceChannel;
    UPROPERTY(Category = "Trace") EDrawDebugTrace DrawDebugType;
    UPROPERTY(Category = "Trace") float TraceLength = 50.0f;

    UPROPERTY(Category = "Decal") bool bSpawnDecal = false;
    UPROPERTY(Category = "Decal") bool bMirrorDecalX = false;
    UPROPERTY(Category = "Decal") bool bMirrorDecalY = false;
    UPROPERTY(Category = "Decal") bool bMirrorDecalZ = false;

    UPROPERTY(Category = "Sound") bool bSpawnSound = true;
    UPROPERTY(Category = "Sound") FName SoundParameterName = NAME_FootstepType;
    UPROPERTY(Category = "Sound") EALSFootstepType FootstepType = EALSFootstepType::Step;
    UPROPERTY(Category = "Sound") bool bOverrideMaskCurve = false;
    UPROPERTY(Category = "Sound") float VolumeMultiplier = 1.0;
    UPROPERTY(Category = "Sound") float PitchMultiplier = 1.0;
    UPROPERTY(Category = "Sound") TSoftObjectPtr<USoundBase> TestSound;

    UPROPERTY(Category = "Niagara") bool bSpawnNiagara = false;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return f"Footstep Type: {FootstepType :n}"; }

    UFUNCTION(BlueprintOverride)
    bool Notify(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, FAnimNotifyEventReference EventReference) const {
        if (MeshComp.isNotValid() || MeshComp.GetOwner().isNotValid())
            return false;

        auto FootstepComponent = UFootstepComponent::Get(MeshComp.GetOwner());
        if (FootstepComponent.isNotValid()) {

#if EDITOR
            // Play test sound in editor
            Gameplay::SpawnSound2D(System::LoadAsset_Blocking(TestSound));
#endif
            return false;
        }

        FFootstepParams params;
        params.FootSocketName = FootSocketName;
        params.TraceChannel = TraceChannel;
        params.DrawDebugType = DrawDebugType;
        params.TraceLength = TraceLength;
        params.bSpawnDecal = bSpawnDecal;
        params.bMirrorDecalX = bMirrorDecalX;
        params.bMirrorDecalY = bMirrorDecalY;
        params.bMirrorDecalZ = bMirrorDecalZ;
        params.bSpawnSound = bSpawnSound;
        params.SoundParameterName = SoundParameterName;
        params.FootstepType = FootstepType;
        params.bOverrideMaskCurve = bOverrideMaskCurve;
        params.VolumeMultiplier = VolumeMultiplier;
        params.PitchMultiplier = PitchMultiplier;
        params.bSpawnNiagara = bSpawnNiagara;

        FootstepComponent.OnFootstep(MeshComp, params);

        return true;
    }
}
