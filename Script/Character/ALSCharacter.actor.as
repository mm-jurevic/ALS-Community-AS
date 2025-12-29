class AALSCharacterAS : ATempBaseCharacter {

    // -------------------- Properties --------------------

    // Get Up Animations TODO: Move to Ragdoll component
    UPROPERTY(Category = Ragdoll) FGetUpAnimations GetUpAnimations;

    // Get Up Animations TODO: Move to Roll component
    UPROPERTY(Category = Roll) FRollAnimations RollAnimations;

    // -------------------- Variables --------------------

    private bool bNeedsColorReset = false;

    // -------------------- Defaults --------------------

    default AIControllerClass = AALSSampleAIController;

    // -------------------- Functions --------------------

    // TODO: use event
    protected void RagdollStart() override {
        ULocomotionSystemComponent::Get(this).GetHeldObjectComponent().ClearHeldObject();
        Super::RagdollStart();
    }

    // TODO: use event
    protected void RagdollEnd() override {
        Super::RagdollEnd();
        ULocomotionSystemComponent::Get(this).GetHeldObjectComponent().UpdateHeldObject();
    }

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

    // TODO: move to Ragdoll component
    UFUNCTION(BlueprintOverride)
    UAnimMontage GetGetUpAnimation(bool bRagdollFaceUpState) {
        switch (OverlayState) {
        case EALSOverlayState::Default:
        case EALSOverlayState::Masculine:
        case EALSOverlayState::Feminine:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_Default : GetUpAnimations.GetUpFront_Default;

        case EALSOverlayState::Rifle:
        case EALSOverlayState::PistolOneHanded:
        case EALSOverlayState::PistolTwoHanded:
        case EALSOverlayState::Binoculars:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_RH : GetUpAnimations.GetUpFront_RH;

        case EALSOverlayState::Injured:
        case EALSOverlayState::Bow:
        case EALSOverlayState::Torch:
        case EALSOverlayState::Barrel:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_LH : GetUpAnimations.GetUpFront_LH;

        case EALSOverlayState::HandsTied:
        case EALSOverlayState::Box:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_2H : GetUpAnimations.GetUpFront_2H;
        }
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
