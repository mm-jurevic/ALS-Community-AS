class URollComponent : UActorComponent {

    access Internal = private, ULocomotionSystemComponent;

    default bReplicates = true;

    UPROPERTY()
    private FRollAnimations RollAnimations;

    /** If player hits to the ground with a specified amount of velocity, switch to breakfall state */
    UPROPERTY()
    access:Internal bool bBreakfallOnLand = true;

    /** If player hits to the ground with an amount of velocity greater than specified value, switch to breakfall state */
    UPROPERTY()
    access:Internal float BreakfallOnLandVelocity = 700;

    protected ATempBaseCharacter OwnerCharacter;

    UFUNCTION(BlueprintOverride)
    protected void BeginPlay() { //
        OwnerCharacter = Cast<ATempBaseCharacter>(GetOwner());
    }

    access:Internal void RollAction(float PlayRate) { Replicated_PlayMontage(GetRollAnimation(), PlayRate); }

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

    private UAnimMontage GetRollAnimation() {
        switch (OwnerCharacter.LocomotionSystemComp.GetOverlayState()) {
        case EALSOverlayState::Default:
        case EALSOverlayState::Masculine:
        case EALSOverlayState::Feminine:
            return RollAnimations.LandRoll_Default;

        case EALSOverlayState::Injured:
        case EALSOverlayState::Bow:
        case EALSOverlayState::Torch:
        case EALSOverlayState::Barrel:
            return RollAnimations.LandRoll_LH;

        case EALSOverlayState::HandsTied:
        case EALSOverlayState::Rifle:
        case EALSOverlayState::Binoculars:
        case EALSOverlayState::Box:
            return RollAnimations.LandRoll_2H;

        case EALSOverlayState::PistolOneHanded:
        case EALSOverlayState::PistolTwoHanded:
            return RollAnimations.LandRoll_RH;
        }
    }
}
