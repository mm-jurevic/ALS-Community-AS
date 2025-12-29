class ULocomotionSystemComponent : UActorComponent {

    // -------------------- Variables --------------------

    private UALSMantleComponentAS MantleComponent;
    private UHeldObjectComponent HeldObjectComponent;
    private URagdollComponent RagdollComponent;
    private URollComponent RollComponent;

    private ATempBaseCharacter OwnerCharacter;

    /** Last time the 'first' crouch/roll button is pressed */
    private float LastStanceInputTime = 0.0;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        HeldObjectComponent = UHeldObjectComponent::Get(GetOwner());
        MantleComponent = UALSMantleComponentAS::Get(GetOwner());
        RagdollComponent = URagdollComponent::Get(GetOwner());
        RollComponent = URollComponent::Get(GetOwner());

        OwnerCharacter = Cast<ATempBaseCharacter>(GetOwner());

        if (MantleComponent.isValid()) {
            MantleComponent.MantleStartEvent.AddUFunction(this, n"OnMantleStart");
            MantleComponent.MantleEndEvent.AddUFunction(this, n"OnMantleEnd");
        }

        if (RagdollComponent.isValid()) {
            RagdollComponent.RagdollStartEvent.AddUFunction(this, n"OnRagdollStart");
            RagdollComponent.RagdollEndEvent.AddUFunction(this, n"OnRagdollEnd");
        }
    }

    void RagdollAction() {
        if (RagdollComponent.isValid()) {
            RagdollComponent.RagdollAction();
        }
    }

    void StanceAction() {
        // Stance Action: Press "Stance Action" to toggle Standing / Crouching, double tap to Roll.

        if (OwnerCharacter.MovementAction != EALSMovementAction::None)
            return;

        if (RollComponent.isValid()) {
            const float PrevStanceInputTime = LastStanceInputTime;
            LastStanceInputTime = World.GetTimeSeconds();

            if (LastStanceInputTime - PrevStanceInputTime <= RollComponent.RollDoubleTapTimeout) {
                RollComponent.Roll(1.15);

                if (OwnerCharacter.Stance == EALSStance::Standing) {
                    OwnerCharacter.SetDesiredStance(EALSStance::Crouching);
                } else if (OwnerCharacter.Stance == EALSStance::Crouching) {
                    OwnerCharacter.SetDesiredStance(EALSStance::Standing);
                }

                return;
            }
        }

        if (OwnerCharacter.MovementState == EALSMovementState::Grounded) {
            if (OwnerCharacter.Stance == EALSStance::Standing) {
                OwnerCharacter.SetDesiredStance(EALSStance::Crouching);
                OwnerCharacter.Crouch();

            } else if (OwnerCharacter.Stance == EALSStance::Crouching) {
                OwnerCharacter.SetDesiredStance(EALSStance::Standing);
                OwnerCharacter.UnCrouch();
            }
        }
    }

    void OnBreakfall() {
        if (RollComponent.isValid()) {
            RollComponent.Roll(1.35);
        }
    }

    UFUNCTION()
    private void OnRagdollStart() {
        if (HeldObjectComponent.isValid()) {
            HeldObjectComponent.ClearHeldObject();
        }

        if (MantleComponent.isValid()) {
            MantleComponent.StopMantiling();
        }
    }

    UFUNCTION()
    private void OnRagdollEnd() {
        if (HeldObjectComponent.isValid()) {
            HeldObjectComponent.UpdateHeldObject();
        }
    }

    // TODO: remove
    UHeldObjectComponent GetHeldObjectComponent() { return HeldObjectComponent; }

    UFUNCTION()
    private void OnMantleStart() { HeldObjectComponent.ClearHeldObject(); }

    UFUNCTION()
    private void OnMantleEnd() { HeldObjectComponent.UpdateHeldObject(); }
}
