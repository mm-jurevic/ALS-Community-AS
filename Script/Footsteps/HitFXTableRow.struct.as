struct FHitFXTableRow {
    UPROPERTY(Category = "Surface") EPhysicalSurface SurfaceType = EPhysicalSurface::SurfaceType_Default;

    UPROPERTY(Category = "Sound") TSoftObjectPtr<USoundBase> Sound;
    UPROPERTY(Category = "Sound") EALSSpawnType SoundSpawnType = EALSSpawnType::Location;

    UPROPERTY(Category = "Sound", meta = (EditCondition = "SoundSpawnType == EALSSpawnType::Attached"))
    EAttachLocation SoundAttachmentType = EAttachLocation::KeepRelativeOffset;

    UPROPERTY(Category = "Sound") FVector SoundLocationOffset = FVector::ZeroVector;
    UPROPERTY(Category = "Sound") FRotator SoundRotationOffset = FRotator::ZeroRotator;

    UPROPERTY(Category = "Decal") TSoftObjectPtr<UMaterialInterface> DecalMaterial;
    UPROPERTY(Category = "Decal") EALSSpawnType DecalSpawnType = EALSSpawnType::Location;

    UPROPERTY(Category = "Decal", meta = (EditCondition = "DecalSpawnType == EALSSpawnType::Attached"))
    EAttachLocation DecalAttachmentType = EAttachLocation::KeepRelativeOffset;

    UPROPERTY(Category = "Decal") float DecalLifeSpan = 10.0;
    UPROPERTY(Category = "Decal") FVector DecalSize = FVector::ZeroVector;
    UPROPERTY(Category = "Decal") FVector DecalLocationOffset = FVector::ZeroVector;
    UPROPERTY(Category = "Decal") FRotator DecalRotationOffset = FRotator::ZeroRotator;

    UPROPERTY(Category = "Niagara") TSoftObjectPtr<UNiagaraSystem> NiagaraSystem;
    UPROPERTY(Category = "Niagara") EALSSpawnType NiagaraSpawnType = EALSSpawnType::Location;

    UPROPERTY(Category = "Niagara", meta = (EditCondition = "NiagaraSpawnType == EALSSpawnType::Attached"))
    EAttachLocation NiagaraAttachmentType = EAttachLocation::KeepRelativeOffset;

    UPROPERTY(Category = "Niagara") FVector NiagaraLocationOffset = FVector::ZeroVector;
    UPROPERTY(Category = "Niagara") FRotator NiagaraRotationOffset = FRotator::ZeroRotator;
};
