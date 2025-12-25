class UFootstepComponent : UActorComponent {

    const FName NAME_Mask_FootstepSound("Mask_FootstepSound");

    // -------------------- Properties --------------------

    UPROPERTY(Category = "Footstep") UDataTable HitDataTable;

    // -------------------- Variables --------------------

    private ACharacter OwnerCharacter;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() { OwnerCharacter = Cast<ACharacter>(GetOwner()); }

    void OnFootstep(USkeletalMeshComponent inMeshComp, FFootstepParams data) {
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
            UAudioComponent spawnedSound = nullptr;

            const float maskCurveValue = inMeshComp.GetAnimInstance().GetCurveValue(NAME_Mask_FootstepSound);
            const float finalVolMult = data.bOverrideMaskCurve ? data.VolumeMultiplier : data.VolumeMultiplier * (1.0 - maskCurveValue);

            switch (hitFX.SoundSpawnType) {
            case EALSSpawnType::Location:
                spawnedSound = Gameplay::SpawnSoundAtLocation(hitFX.Sound.Get(), hit.Location + hitFX.SoundLocationOffset, hitFX.SoundRotationOffset, finalVolMult, data.PitchMultiplier);
                break;

            case EALSSpawnType::Attached:
                spawnedSound = Gameplay::SpawnSoundAttached(hitFX.Sound.Get(),
                                                            inMeshComp,
                                                            data.FootSocketName,
                                                            hitFX.SoundLocationOffset,
                                                            hitFX.SoundRotationOffset,
                                                            hitFX.SoundAttachmentType,
                                                            true,
                                                            finalVolMult,
                                                            data.PitchMultiplier);
                break;
            }
            if (spawnedSound.isValid()) {
                spawnedSound.SetIntParameter(data.SoundParameterName, int(data.FootstepType));
            }
        }

        // VFX

        if (data.bSpawnNiagara && System::LoadAsset_Blocking(hitFX.NiagaraSystem).isValid()) {
            UNiagaraComponent SpawnedParticle = nullptr;
            const FVector location = hit.Location + OwnerCharacter.ActorTransform.TransformVector(hitFX.DecalLocationOffset);

            switch (hitFX.NiagaraSpawnType) {
            case EALSSpawnType::Location:
                SpawnedParticle = Niagara::SpawnSystemAtLocation(hitFX.NiagaraSystem.Get(), location, footRotation + hitFX.NiagaraRotationOffset);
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
            const FVector location = hit.Location + OwnerCharacter.ActorTransform.TransformVector(hitFX.DecalLocationOffset);

            const FVector decalSize = FVector(data.bMirrorDecalX ? -hitFX.DecalSize.X : hitFX.DecalSize.X,
                                              data.bMirrorDecalY ? -hitFX.DecalSize.Y : hitFX.DecalSize.Y,
                                              data.bMirrorDecalZ ? -hitFX.DecalSize.Z : hitFX.DecalSize.Z);

            UDecalComponent SpawnedDecal = nullptr;

            switch (hitFX.DecalSpawnType) {
            case EALSSpawnType::Location:
                SpawnedDecal = Gameplay::SpawnDecalAtLocation(hitFX.DecalMaterial.Get(), decalSize, location, footRotation + hitFX.DecalRotationOffset, hitFX.DecalLifeSpan);
                break;

            case EALSSpawnType::Attached:
                SpawnedDecal = Gameplay::SpawnDecalAttached(hitFX.DecalMaterial.Get(),
                                                            decalSize,
                                                            hit.Component,
                                                            NAME_None,
                                                            location,
                                                            footRotation + hitFX.DecalRotationOffset,
                                                            hitFX.DecalAttachmentType,
                                                            hitFX.DecalLifeSpan);
                break;
            }
        }
    }
}
