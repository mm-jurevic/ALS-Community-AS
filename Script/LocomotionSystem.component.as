class ULocomotionSystemComponent : UActorComponent {

    // -------------------- Variables --------------------

    // TODO: private set all
    private UMantleComponent MantleComponent;
    UHeldObjectComponent HeldObjectComponent;
    URagdollComponent RagdollComponent;
    private URollComponent RollComponent;
    AALSCameraManagerAS CameraManager;

    private ATempBaseCharacter OwnerCharacter;

    /** Last time the 'first' crouch/roll button is pressed */
    private float LastStanceInputTime = 0.0;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        HeldObjectComponent = UHeldObjectComponent::Get(GetOwner());
        MantleComponent = UMantleComponent::Get(GetOwner());
        RagdollComponent = URagdollComponent::Get(GetOwner());
        RollComponent = URollComponent::Get(GetOwner());
        OwnerCharacter = Cast<ATempBaseCharacter>(GetOwner());

        APlayerController Controller = Cast<APlayerController>(OwnerCharacter.Controller);
        if (Controller.isValid()) {
            CameraManager = Cast<AALSCameraManagerAS>(Controller.PlayerCameraManager);
        }

        if (MantleComponent.isValid()) {
            MantleComponent.MantleStartEvent.AddUFunction(this, n"OnMantleStart");
            MantleComponent.MantleEndEvent.AddUFunction(this, n"OnMantleEnd");
        }

        if (RagdollComponent.isValid()) {
            RagdollComponent.RagdollStartEvent.AddUFunction(this, n"OnRagdollStart");
            RagdollComponent.RagdollEndEvent.AddUFunction(this, n"OnRagdollEnd");
        }

        if (CameraManager.isValid()) {
            CameraManager.ViewModeChangeEvent.AddUFunction(this, n"OnViewModeChanged");
        }
    }

    void ForceUpdateCharacterState() {
        OwnerCharacter.SetGait(OwnerCharacter.DesiredGait, true);
        OwnerCharacter.SetStance(OwnerCharacter.DesiredStance, true);
        OwnerCharacter.SetRotationMode(OwnerCharacter.DesiredRotationMode, true);
        if (HeldObjectComponent.isValid()) {
            HeldObjectComponent.SetOverlayState(HeldObjectComponent.OverlayState, true);
        }

        OwnerCharacter.SetMovementState(OwnerCharacter.MovementState, true);
        OwnerCharacter.SetMovementAction(OwnerCharacter.MovementAction, true);
    }

    EALSViewMode GetViewMode() const { //
        return CameraManager.isValid() ? CameraManager.ViewMode : EALSViewMode::ThirdPerson;
    }

    EALSOverlayState GetOverlayState() const { //
        return HeldObjectComponent.isValid() ? HeldObjectComponent.OverlayState : EALSOverlayState::Default;
    }

    int32 GetOverlayOverrideState() const { //
        return HeldObjectComponent.isValid() ? HeldObjectComponent.OverlayOverrideState : 0;
    }

    bool CheckRagdollOnLand(float VelZ) {
        if (RagdollComponent.isNotValid())
            return false;

        bool bDoRagdoll = RagdollComponent.bRagdollOnLand && VelZ > RagdollComponent.RagdollOnLandVelocity;
        if (bDoRagdoll) {
            RagdollComponent.ReplicatedRagdollStart();
        }

        return bDoRagdoll;
    }

    bool CheckBreakfallOnLand(float VelZ) {
        if (RollComponent.isNotValid())
            return false;

        bool bDoBreakfall = RollComponent.bBreakfallOnLand && VelZ > RollComponent.BreakfallOnLandVelocity;
        if (bDoBreakfall) {
            RollComponent.Roll(1.35);
        }

        return bDoBreakfall;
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

    UFUNCTION()
    private void OnMantleStart() { HeldObjectComponent.ClearHeldObject(); }

    UFUNCTION()
    private void OnMantleEnd() { HeldObjectComponent.UpdateHeldObject(); }

    UFUNCTION()
    private void OnViewModeChanged(EALSViewMode NewViewMode, EALSViewMode OldViewMode) {
        if (NewViewMode == EALSViewMode::ThirdPerson) {
            if (OwnerCharacter.RotationMode == EALSRotationMode::VelocityDirection || OwnerCharacter.RotationMode == EALSRotationMode::LookingDirection) {
                // If Third Person, set the rotation mode back to the desired mode.
                OwnerCharacter.SetRotationMode(OwnerCharacter.DesiredRotationMode);
            }
        } else if (NewViewMode == EALSViewMode::FirstPerson && OwnerCharacter.RotationMode == EALSRotationMode::VelocityDirection) {
            // If First Person, set the rotation mode to looking direction if currently in the velocity direction mode.
            OwnerCharacter.SetRotationMode(EALSRotationMode::LookingDirection);
        }
    }
}
