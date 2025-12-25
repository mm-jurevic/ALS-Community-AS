struct FHitFXTableRow {

    UPROPERTY(EditAnywhere, Category = "Surface")
    EPhysicalSurface SurfaceType = EPhysicalSurface::SurfaceType_Default;

    UPROPERTY(EditAnywhere, Category = "Sound")
    TSoftObjectPtr<USoundBase> Sound = nullptr;

    UPROPERTY(EditAnywhere, Category = "Sound")
    EALSSpawnType SoundSpawnType = EALSSpawnType::Location;

    UPROPERTY(EditAnywhere, Category = "Sound", meta = (EditCondition = "SoundSpawnType == EALSSpawnType::Attached"))
    EAttachLocation SoundAttachmentType = EAttachLocation::KeepRelativeOffset;

    UPROPERTY(EditAnywhere, Category = "Sound")
    FVector SoundLocationOffset = FVector::ZeroVector;

    UPROPERTY(EditAnywhere, Category = "Sound")
    FRotator SoundRotationOffset = FRotator::ZeroRotator;

    UPROPERTY(EditAnywhere, Category = "Decal")
    TSoftObjectPtr<UMaterialInterface> DecalMaterial = nullptr;

    UPROPERTY(EditAnywhere, Category = "Decal")
    EALSSpawnType DecalSpawnType = EALSSpawnType::Location;

    UPROPERTY(EditAnywhere, Category = "Decal", meta = (EditCondition = "DecalSpawnType == EALSSpawnType::Attached"))
    EAttachLocation DecalAttachmentType = EAttachLocation::KeepRelativeOffset;

    UPROPERTY(EditAnywhere, Category = "Decal")
    float DecalLifeSpan = 10.0;

    UPROPERTY(EditAnywhere, Category = "Decal")
    FVector DecalSize = FVector::ZeroVector;

    UPROPERTY(EditAnywhere, Category = "Decal")
    FVector DecalLocationOffset = FVector::ZeroVector;

    UPROPERTY(EditAnywhere, Category = "Decal")
    FRotator DecalRotationOffset = FRotator::ZeroRotator;

    UPROPERTY(EditAnywhere, Category = "Niagara")
    TSoftObjectPtr<UNiagaraSystem> NiagaraSystem = nullptr;

    UPROPERTY(EditAnywhere, Category = "Niagara")
    EALSSpawnType NiagaraSpawnType = EALSSpawnType::Location;

    UPROPERTY(EditAnywhere, Category = "Niagara", meta = (EditCondition = "NiagaraSpawnType == EALSSpawnType::Attached"))
    EAttachLocation NiagaraAttachmentType = EAttachLocation::KeepRelativeOffset;

    UPROPERTY(EditAnywhere, Category = "Niagara")
    FVector NiagaraLocationOffset = FVector::ZeroVector;

    UPROPERTY(EditAnywhere, Category = "Niagara")
    FRotator NiagaraRotationOffset = FRotator::ZeroRotator;
};
