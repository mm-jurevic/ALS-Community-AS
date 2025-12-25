class UFootstepComponent : UActorComponent {

    const FName NAME_Mask_FootstepSound("Mask_FootstepSound");

    // -------------------- Properties --------------------

    UPROPERTY(Category = "Footstep") UDataTable HitDataTable;

    // -------------------- Variables --------------------

    private ACharacter OwnerCharacter;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() { OwnerCharacter = Cast<ACharacter>(GetOwner()); }

    void OnFootstep(USkeletalMeshComponent inMeshComp, FFootstepData data) {
        if (HitDataTable.isNotValid())
            return;

        check(inMeshComp == OwnerCharacter.Mesh);

        const FVector footLocation = inMeshComp.GetSocketLocation(data.FootSocketName);
        const FRotator footRotation = inMeshComp.GetSocketRotation(data.FootSocketName);
        const FVector traceEnd = footLocation - OwnerCharacter.GetActorUpVector() * data.TraceLength;

        FHitResult hit;

        if (!System::LineTraceSingle(footLocation, traceEnd, data.TraceChannel, true, OwnerCharacter.GetAttachedActors(true), data.DrawDebugType, hit, true))
            return;

        if (hit.PhysMaterial.isNotValid())
            return;

        const EPhysicalSurface surfaceType = hit.PhysMaterial.SurfaceType;

        TArray<FHitFXTableRow> hitFXRows;
        hitFXRows.Reset();

        HitDataTable.GetAllRows(hitFXRows);

        FHitFXTableRow hitFX;
        bool bFound = false;
        for (auto it : hitFXRows) {
            if (it.SurfaceType == surfaceType) {
                hitFX = it;
                bFound = true;
            }
        }
        if (!bFound) {
            for (auto it : hitFXRows) {
                if (it.SurfaceType == EPhysicalSurface::SurfaceType_Default) {
                    hitFX = it;
                    bFound = true;
                }
            }
        }

        if (!bFound)
            return;

        // SOUND

        if (data.bSpawnSound && System::LoadAsset_Blocking(hitFX.Sound).isValid()) {
            UAudioComponent SpawnedSound = nullptr;

            const float MaskCurveValue = inMeshComp.GetAnimInstance().GetCurveValue(NAME_Mask_FootstepSound);
            const float FinalVolMult = data.bOverrideMaskCurve ? data.VolumeMultiplier : data.VolumeMultiplier * (1.0f - MaskCurveValue);

            switch (hitFX.SoundSpawnType) {
            case EALSSpawnType::Location:
                SpawnedSound = Gameplay::SpawnSoundAtLocation(hitFX.Sound.Get(), hit.Location + hitFX.SoundLocationOffset, hitFX.SoundRotationOffset, FinalVolMult, data.PitchMultiplier);
                break;

            case EALSSpawnType::Attached:
                SpawnedSound = Gameplay::SpawnSoundAttached(hitFX.Sound.Get(),
                                                            inMeshComp,
                                                            data.FootSocketName,
                                                            hitFX.SoundLocationOffset,
                                                            hitFX.SoundRotationOffset,
                                                            hitFX.SoundAttachmentType,
                                                            true,
                                                            FinalVolMult,
                                                            data.PitchMultiplier);
                break;
            }
            if (SpawnedSound.isValid()) {
                SpawnedSound.SetIntParameter(data.SoundParameterName, int(data.FootstepType));
            }
        }

        // VFX

        if (data.bSpawnNiagara && System::LoadAsset_Blocking(hitFX.NiagaraSystem).isValid()) {
            UNiagaraComponent SpawnedParticle = nullptr;
            const FVector Location = hit.Location + OwnerCharacter.ActorTransform.TransformVector(hitFX.DecalLocationOffset);

            switch (hitFX.NiagaraSpawnType) {
            case EALSSpawnType::Location:
                SpawnedParticle = Niagara::SpawnSystemAtLocation(hitFX.NiagaraSystem.Get(), Location, footRotation + hitFX.NiagaraRotationOffset);
                break;

            case EALSSpawnType::Attached:
                SpawnedParticle = Niagara::SpawnSystemAttached(hitFX.NiagaraSystem.Get(),
                                                               inMeshComp,
                                                               data.FootSocketName,
                                                               hitFX.NiagaraLocationOffset,
                                                               hitFX.NiagaraRotationOffset,
                                                               hitFX.NiagaraAttachmentType,
                                                               true);
                break;
            }
        }

        // DECAL

        if (data.bSpawnDecal && System::LoadAsset_Blocking(hitFX.DecalMaterial).isValid()) {
            const FVector Location = hit.Location + OwnerCharacter.ActorTransform.TransformVector(hitFX.DecalLocationOffset);

            const FVector DecalSize = FVector(data.bMirrorDecalX ? -hitFX.DecalSize.X : hitFX.DecalSize.X,
                                              data.bMirrorDecalY ? -hitFX.DecalSize.Y : hitFX.DecalSize.Y,
                                              data.bMirrorDecalZ ? -hitFX.DecalSize.Z : hitFX.DecalSize.Z);

            UDecalComponent SpawnedDecal = nullptr;

            switch (hitFX.DecalSpawnType) {
            case EALSSpawnType::Location:
                SpawnedDecal = Gameplay::SpawnDecalAtLocation(hitFX.DecalMaterial.Get(), DecalSize, Location, footRotation + hitFX.DecalRotationOffset, hitFX.DecalLifeSpan);
                break;

            case EALSSpawnType::Attached:
                SpawnedDecal = Gameplay::SpawnDecalAttached(hitFX.DecalMaterial.Get(),
                                                            DecalSize,
                                                            hit.Component,
                                                            NAME_None,
                                                            Location,
                                                            footRotation + hitFX.DecalRotationOffset,
                                                            hitFX.DecalAttachmentType,
                                                            hitFX.DecalLifeSpan);
                break;
            }
        }
    }
}
