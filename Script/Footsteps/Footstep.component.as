class UFootstepComponent : UActorComponent {

    const FName NAME_Mask_FootstepSound("Mask_FootstepSound");

    UPROPERTY(meta = (RequiredAssetDataTags = "RowStructure=/Script/Angelscript.HitFXTableRow"), Category = "ALS")
    UDataTable HitDataTable;

    private ACharacter OwnerCharacter;

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        if (!ensure(HitDataTable.IsValid())) {
            PrintWarning("`HitDataTable` is not set");
            return;
        }

        OwnerCharacter = Cast<ACharacter>(GetOwner());
    }

    void OnFootstep(USkeletalMeshComponent InMeshComp, FFootstepParams Data) {
        if (HitDataTable.IsNotValid())
            return;

        if (OwnerCharacter.IsNotValid())
            return;

        check(InMeshComp == OwnerCharacter.Mesh);

        const FVector FootLocation = InMeshComp.GetSocketLocation(Data.FootSocketName);
        const FRotator FootRotation = InMeshComp.GetSocketRotation(Data.FootSocketName);
        const FVector TraceEnd = FootLocation - OwnerCharacter.GetActorUpVector() * Data.TraceLength;

        FHitResult Hit;

        if (!System::LineTraceSingle(FootLocation, TraceEnd, Data.TraceChannel, true, OwnerCharacter.GetAttachedActors(true), Data.DrawDebugType, Hit, true))
            return;

        if (Hit.PhysMaterial.IsNotValid())
            return;

        const EPhysicalSurface SurfaceType = Hit.PhysMaterial.SurfaceType;

        TArray<FHitFXTableRow> HitFXRows;
        HitFXRows.Reset();

        HitDataTable.GetAllRows(HitFXRows);

        FHitFXTableRow HitFX;
        bool bFound = false;
        for (auto it : HitFXRows) {
            if (it.SurfaceType == SurfaceType) {
                HitFX = it;
                bFound = true;
            }
        }
        if (!bFound) {
            for (auto it : HitFXRows) {
                if (it.SurfaceType == EPhysicalSurface::SurfaceType_Default) {
                    HitFX = it;
                    bFound = true;
                }
            }
        }

        if (!bFound)
            return;

        // SOUND

        if (Data.bSpawnSound && System::LoadAsset_Blocking(HitFX.Sound).IsValid()) {
            UAudioComponent SpawnedSound = nullptr;

            const float MaskCurveValue = InMeshComp.GetAnimInstance().GetCurveValue(NAME_Mask_FootstepSound);
            const float FinalVolMult = Data.bOverrideMaskCurve ? Data.VolumeMultiplier : Data.VolumeMultiplier * (1.0 - MaskCurveValue);

            switch (HitFX.SoundSpawnType) {
            case EALSSpawnType::Location:
                SpawnedSound = Gameplay::SpawnSoundAtLocation(HitFX.Sound.Get(), Hit.Location + HitFX.SoundLocationOffset, HitFX.SoundRotationOffset, FinalVolMult, Data.PitchMultiplier);
                break;

            case EALSSpawnType::Attached:
                SpawnedSound = Gameplay::SpawnSoundAttached(HitFX.Sound.Get(),
                                                            InMeshComp,
                                                            Data.FootSocketName,
                                                            HitFX.SoundLocationOffset,
                                                            HitFX.SoundRotationOffset,
                                                            HitFX.SoundAttachmentType,
                                                            true,
                                                            FinalVolMult,
                                                            Data.PitchMultiplier);
                break;
            }
            if (SpawnedSound.IsValid()) {
                SpawnedSound.SetIntParameter(Data.SoundParameterName, int(Data.FootstepType));
            }
        }

        // VFX

        if (Data.bSpawnNiagara && System::LoadAsset_Blocking(HitFX.NiagaraSystem).IsValid()) {
            UNiagaraComponent SpawnedParticle = nullptr;
            const FVector Location = Hit.Location + OwnerCharacter.ActorTransform.TransformVector(HitFX.DecalLocationOffset);

            switch (HitFX.NiagaraSpawnType) {
            case EALSSpawnType::Location:
                SpawnedParticle = Niagara::SpawnSystemAtLocation(HitFX.NiagaraSystem.Get(), Location, FootRotation + HitFX.NiagaraRotationOffset);
                break;

            case EALSSpawnType::Attached:
                SpawnedParticle = Niagara::SpawnSystemAttached(HitFX.NiagaraSystem.Get(),
                                                               InMeshComp,
                                                               Data.FootSocketName,
                                                               HitFX.NiagaraLocationOffset,
                                                               HitFX.NiagaraRotationOffset,
                                                               HitFX.NiagaraAttachmentType,
                                                               true);
                break;
            }
        }

        // DECAL

        if (Data.bSpawnDecal && System::LoadAsset_Blocking(HitFX.DecalMaterial).IsValid()) {
            const FVector Location = Hit.Location + OwnerCharacter.ActorTransform.TransformVector(HitFX.DecalLocationOffset);

            const FVector DecalSize = FVector(Data.bMirrorDecalX ? -HitFX.DecalSize.X : HitFX.DecalSize.X,
                                              Data.bMirrorDecalY ? -HitFX.DecalSize.Y : HitFX.DecalSize.Y,
                                              Data.bMirrorDecalZ ? -HitFX.DecalSize.Z : HitFX.DecalSize.Z);

            UDecalComponent SpawnedDecal = nullptr;

            switch (HitFX.DecalSpawnType) {
            case EALSSpawnType::Location:
                SpawnedDecal = Gameplay::SpawnDecalAtLocation(HitFX.DecalMaterial.Get(), DecalSize, Location, FootRotation + HitFX.DecalRotationOffset, HitFX.DecalLifeSpan);
                break;

            case EALSSpawnType::Attached:
                SpawnedDecal = Gameplay::SpawnDecalAttached(HitFX.DecalMaterial.Get(),
                                                            DecalSize,
                                                            Hit.Component,
                                                            NAME_None,
                                                            Location,
                                                            FootRotation + HitFX.DecalRotationOffset,
                                                            HitFX.DecalAttachmentType,
                                                            HitFX.DecalLifeSpan);
                break;
            }
        }
    }
}
