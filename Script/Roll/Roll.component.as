class URollComponent : UActorComponent {

    access Internal = private, ULocomotionSystemComponent;

    default bReplicates = true;

    // ---------------- Properties ------------------------

    /** If player hits to the ground with a specified amount of velocity, switch to breakfall state */
    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    access:Internal bool bBreakfallOnLand = true;

    /** If player hits to the ground with an amount of velocity greater than specified value, switch to breakfall state */
    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    access:Internal float BreakfallOnLandVelocity = 700;

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    private TSubclassOf<URollAssetResolver> AssetResolverClass;

    // ---------------- Variables ------------------------

    private ACharacter OwnerCharacter;
    private ULocomotionSystemComponent LocomotionComponent;
    private URollAssetResolver AssetResolver = nullptr;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    protected void BeginPlay() {
        OwnerCharacter = Cast<ACharacter>(GetOwner());
        LocomotionComponent = ULocomotionSystemComponent::Get(OwnerCharacter);

        if (ensure(AssetResolverClass.IsValid())) {
            AssetResolver = NewObject(this, AssetResolverClass);
        } else {
            printWarning("`AssetResolverClass` is not set");
        }
    }

    access:Internal void RollAction(float PlayRate) {
        Replicated_PlayMontage( //
            AssetResolver.GetRollAnimation(LocomotionComponent),
            PlayRate);
    }

    private void Replicated_PlayMontage(UAnimMontage Montage, float PlayRate) {
        // Roll: Simply play a Root Motion Montage.
        if (OwnerCharacter.Mesh.GetAnimInstance().isValid()) {
            OwnerCharacter.Mesh.GetAnimInstance().Montage_Play(Montage, PlayRate);

            Server_PlayMontage(Montage, PlayRate);
        }
    }

    UFUNCTION(Server)
    private void Server_PlayMontage(UAnimMontage Montage, float PlayRate) {
        // TODO: make play montage mixin for char
        if (OwnerCharacter.Mesh.GetAnimInstance().isValid()) {
            OwnerCharacter.Mesh.GetAnimInstance().Montage_Play(Montage, PlayRate);
        }

        OwnerCharacter.ForceNetUpdate();
        Multicast_PlayMontage(Montage, PlayRate);
    }

    UFUNCTION(NetMulticast)
    private void Multicast_PlayMontage(UAnimMontage Montage, float PlayRate) {
        if (OwnerCharacter.Mesh.GetAnimInstance().isValid() && !OwnerCharacter.IsLocallyControlled()) {
            OwnerCharacter.Mesh.GetAnimInstance().Montage_Play(Montage, PlayRate);
        }
    }
}
