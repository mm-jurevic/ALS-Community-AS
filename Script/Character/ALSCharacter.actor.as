class AALSCharacterAS : ATempBaseCharacter {

    // -------------------- Properties --------------------

    // Get Up Animations TODO: Move to Roll component
    UPROPERTY(Category = Roll) FRollAnimations RollAnimations;

    // -------------------- Variables --------------------

    private bool bNeedsColorReset = false;

    // -------------------- Functions --------------------

    ECollisionChannel GetThirdPersonTraceParams(FVector& TraceOrigin, float& TraceRadius) override {
        const FName CameraSocketName = bRightShoulder ? n"TP_CameraTrace_R" : n"TP_CameraTrace_L";
        TraceOrigin = Mesh.GetSocketLocation(CameraSocketName);
        TraceRadius = 15.0f; // TODO: magic num

        return ECollisionChannel::ECC_Camera;
    }

    FTransform GetThirdPersonPivotTarget() override { return FTransform(GetActorRotation(), (Mesh.GetSocketLocation(n"Head") + Mesh.GetSocketLocation(n"root")) / 2.0, FVector::OneVector); }

    // TODO use event
    protected void OnOverlayStateChanged(EALSOverlayState PreviousState) override {
        Super::OnOverlayStateChanged(PreviousState);
        ULocomotionSystemComponent::Get(this).GetHeldObjectComponent().UpdateHeldObject();
    }

    // TODO: move to Roll component
    UFUNCTION(BlueprintOverride)
    UAnimMontage GetRollAnimation() {
        switch (OverlayState) {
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
