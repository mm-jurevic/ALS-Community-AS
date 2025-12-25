/**
 * Character footstep anim notify
 */
class FootstepNotify : UAnimNotify {

    // const FName NAME_Mask_FootstepSound("Mask_FootstepSound");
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
    bool Notify(USkeletalMeshComponent meshComp, UAnimSequenceBase animation, FAnimNotifyEventReference eventReference) const {
        if (meshComp.isNotValid())
            return false;

        auto footstepComponent = UFootstepComponent::Get(meshComp.GetOwner());
        if (footstepComponent.isNotValid()) {
            // Play test sound in editor
            Gameplay::SpawnSound2D(System::LoadAsset_Blocking(TestSound));
            return false;
        }


        FFootstepData params;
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


        footstepComponent.OnFootstep(meshComp, params);

        // if (meshOwner.HitDataTable.isValid()) {
        //     check(World.isValid());

        //     const FVector footLocation = meshComp.GetSocketLocation(FootSocketName);
        //     const FRotator FootRotation = meshComp.GetSocketRotation(FootSocketName);
        //     const FVector traceEnd = footLocation - meshOwner.GetActorUpVector() * TraceLength;

        //     FHitResult hit;

        //     if (System::LineTraceSingle(footLocation, traceEnd, TraceChannel, true, meshOwner.GetAttachedActors(true), DrawDebugType, hit, true)) {
        //         if (hit.PhysMaterial.isNotValid())
        //             return false;

        //         const EPhysicalSurface surfaceType = hit.PhysMaterial.SurfaceType;

        //         TArray<FHitFXTableRow> hitFXRows;
        //         hitFXRows.Reset();

        //         meshOwner.HitDataTable.GetAllRows(hitFXRows);

        //         FHitFXTableRow hitFX;
        //         bool bFound = false;
        //         for (auto it : hitFXRows) {
        //             if (it.SurfaceType == surfaceType) {
        //                 hitFX = it;
        //                 bFound = true;
        //             }
        //         }
        //         if (!bFound) {
        //             for (auto it : hitFXRows) {
        //                 if (it.SurfaceType == EPhysicalSurface::SurfaceType_Default) {
        //                     hitFX = it;
        //                     bFound = true;
        //                 }
        //             }
        //         }

        //         if (!bFound)
        //             return false;

        //         // SOUND

        //         if (bSpawnSound && System::LoadAsset_Blocking(hitFX.Sound).isValid()) {
        //             UAudioComponent SpawnedSound = nullptr;

        //             const float MaskCurveValue = meshComp.GetAnimInstance().GetCurveValue(NAME_Mask_FootstepSound);
        //             const float FinalVolMult = bOverrideMaskCurve ? VolumeMultiplier : VolumeMultiplier * (1.0f - MaskCurveValue);

        //             switch (hitFX.SoundSpawnType) {
        //             case EALSSpawnType::Location:
        //                 SpawnedSound = Gameplay::SpawnSoundAtLocation(hitFX.Sound.Get(), hit.Location + hitFX.SoundLocationOffset, hitFX.SoundRotationOffset, FinalVolMult, PitchMultiplier);
        //                 break;

        //             case EALSSpawnType::Attached:
        //                 SpawnedSound = Gameplay::SpawnSoundAttached(hitFX.Sound.Get(),
        //                                                             meshComp,
        //                                                             FootSocketName,
        //                                                             hitFX.SoundLocationOffset,
        //                                                             hitFX.SoundRotationOffset,
        //                                                             hitFX.SoundAttachmentType,
        //                                                             true,
        //                                                             FinalVolMult,
        //                                                             PitchMultiplier);
        //                 break;
        //             }
        //             if (SpawnedSound.isValid()) {
        //                 SpawnedSound.SetIntParameter(SoundParameterName, int(FootstepType));
        //             }
        //         }

        //         // FX

        //         if (bSpawnNiagara && System::LoadAsset_Blocking(hitFX.NiagaraSystem).isValid()) {
        //             UNiagaraComponent SpawnedParticle = nullptr;
        //             const FVector Location = hit.Location + meshOwner.ActorTransform.TransformVector(hitFX.DecalLocationOffset);

        //             switch (hitFX.NiagaraSpawnType) {
        //             case EALSSpawnType::Location:
        //                 SpawnedParticle = Niagara::SpawnSystemAtLocation(hitFX.NiagaraSystem.Get(), Location, FootRotation + hitFX.NiagaraRotationOffset);
        //                 break;

        //             case EALSSpawnType::Attached:
        //                 SpawnedParticle = Niagara::SpawnSystemAttached(hitFX.NiagaraSystem.Get(),
        //                                                                meshComp,
        //                                                                FootSocketName,
        //                                                                hitFX.NiagaraLocationOffset,
        //                                                                hitFX.NiagaraRotationOffset,
        //                                                                hitFX.NiagaraAttachmentType,
        //                                                                true);
        //                 break;
        //             }
        //         }

        //         // DECAL

        //         if (bSpawnDecal && System::LoadAsset_Blocking(hitFX.DecalMaterial).isValid()) {
        //             const FVector Location = hit.Location + meshOwner.ActorTransform.TransformVector(hitFX.DecalLocationOffset);

        //             const FVector DecalSize =
        //                 FVector(bMirrorDecalX ? -hitFX.DecalSize.X : hitFX.DecalSize.X, bMirrorDecalY ? -hitFX.DecalSize.Y : hitFX.DecalSize.Y, bMirrorDecalZ ? -hitFX.DecalSize.Z :
        //                 hitFX.DecalSize.Z);

        //             UDecalComponent SpawnedDecal = nullptr;

        //             switch (hitFX.DecalSpawnType) {
        //             case EALSSpawnType::Location:
        //                 SpawnedDecal = Gameplay::SpawnDecalAtLocation(hitFX.DecalMaterial.Get(), DecalSize, Location, FootRotation + hitFX.DecalRotationOffset, hitFX.DecalLifeSpan);
        //                 break;

        //             case EALSSpawnType::Attached:
        //                 SpawnedDecal = Gameplay::SpawnDecalAttached(hitFX.DecalMaterial.Get(),
        //                                                             DecalSize,
        //                                                             hit.Component,
        //                                                             NAME_None,
        //                                                             Location,
        //                                                             FootRotation + hitFX.DecalRotationOffset,
        //                                                             hitFX.DecalAttachmentType,
        //                                                             hitFX.DecalLifeSpan);
        //                 break;
        //             }
        //         }
        //     }
        // }

        return true;
    }
}
