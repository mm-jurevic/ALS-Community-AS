event void FEvent_OnJumped();

class ULocomotionSystemComponent : UActorComponent {

    // -------------------- Variables --------------------

    // TODO: private set all
    private UMantleComponent MantleComponent;
    UOverlayComponent HeldObjectComponent;
    URagdollComponent RagdollComponent;
    private URollComponent RollComponent;
    UALSMovementComponent CharacterMovementComp;
    AALSCameraManagerAS CameraManager;

    private ATempBaseCharacter OwnerCharacter;

    FEvent_OnJumped OnJumpedDelegate;

    /** Last time the 'first' crouch/roll button is pressed */
    private float LastStanceInputTime = 0.0;

    default bReplicates = true;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        HeldObjectComponent = UOverlayComponent::Get(GetOwner());
        if (HeldObjectComponent.isValid()) {
            HeldObjectComponent.InitComponent();
        }

        MantleComponent = UMantleComponent::Get(GetOwner());
        RagdollComponent = URagdollComponent::Get(GetOwner());
        RollComponent = URollComponent::Get(GetOwner());
        CharacterMovementComp = UALSMovementComponent::Get(GetOwner());
        OwnerCharacter = Cast<ATempBaseCharacter>(GetOwner());

        OwnerCharacter.LandedDelegate.AddUFunction(this, n"OnLanded");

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

        CharacterMovementComp.MovementStateChanged.AddUFunction(this, n"OnMovementStateChanged");
        CharacterMovementComp.MovementActionChanged.AddUFunction(this, n"OnMovementActionChanged");
        CharacterMovementComp.StanceChanged.AddUFunction(this, n"OnStanceChanged");
        CharacterMovementComp.GaitChanged.AddUFunction(this, n"OnGaitChanged");
        CharacterMovementComp.RotationModeChanged.AddUFunction(this, n"OnRotationModeChanged");
    }

    // TODO remove
    void ForceUpdateCharacterState() {
        CharacterMovementComp.SetGait(CharacterMovementComp.DesiredGait, true);
        CharacterMovementComp.SetStance(CharacterMovementComp.DesiredStance, true);
        CharacterMovementComp.SetRotationMode(CharacterMovementComp.DesiredRotationMode, true);

        if (HeldObjectComponent.isValid()) {
            HeldObjectComponent.SetOverlayState(HeldObjectComponent.OverlayState, true);
        }

        CharacterMovementComp.SetMovementState(CharacterMovementComp.MovementState, true);
        CharacterMovementComp.SetMovementAction(CharacterMovementComp.MovementAction, true);
    }

    EALSViewMode GetViewMode() const { //
        return CameraManager.isValid() ? CameraManager.ViewMode : EALSViewMode::ThirdPerson;
    }

    EMovementMode GetMovementMode() const { return CharacterMovementComp.MovementMode; }
    void SetMovementMode(EMovementMode Mode) const { CharacterMovementComp.SetMovementMode(Mode); }

    EALSMovementState GetMovementState() const { return CharacterMovementComp.MovementState; }
    void SetMovementState(EALSMovementState State) { CharacterMovementComp.SetMovementState(State); }
    EALSMovementState GetPrevMovementState() const { return CharacterMovementComp.PrevMovementState; }
    EALSMovementAction GetMovementAction() const { return CharacterMovementComp.MovementAction; }
    EALSStance GetStance() const { return CharacterMovementComp.Stance; }
    EALSGait GetGait() const { return CharacterMovementComp.Gait; }
    EALSGait GetDesiredGait() const { return CharacterMovementComp.DesiredGait; }

    FVector GetMovementInput() const { return CharacterMovementComp.ReplicatedCurrentAcceleration; }
    float GetMovementInputAmount() const { return CharacterMovementComp.MovementInputAmount; }
    bool HasMovementInput() const { return CharacterMovementComp.bHasMovementInput; }
    bool IsMoving() const { return CharacterMovementComp.bIsMoving; }
    FVector GetAcceleration() const { return CharacterMovementComp.Acceleration; }
    float GetSpeed() const { return CharacterMovementComp.Speed; }

    EALSRotationMode GetRotationMode() const { return CharacterMovementComp.RotationMode; }
    void SetRotationMode(EALSRotationMode NewRotationMode) { CharacterMovementComp.SetRotationMode(NewRotationMode, bForce = false); }
    FRotator GetLastVelocityRotation() const { return CharacterMovementComp.LastVelocityRotation; }

    float GetAimYawRate() const { return CharacterMovementComp.AimYawRate; }
    FRotator GetAimingRotation() const { return CharacterMovementComp.AimingRotation; }
    FRotator GetTargetRotation() const { return CharacterMovementComp.TargetRotation; }

    EALSGroundedEntryState GetGroundedEntryState() const { return CharacterMovementComp.GroundedEntryState; }

    EALSOverlayState GetOverlayState() const { return HeldObjectComponent.isValid() ? HeldObjectComponent.OverlayState : EALSOverlayState::Default; }
    void SetOverlayState(EALSOverlayState NewState) {
        if (HeldObjectComponent.isValid()) {
            HeldObjectComponent.SetOverlayState(NewState);
        }
    }

    int32 GetOverlayOverrideState() const { return HeldObjectComponent.isValid() ? HeldObjectComponent.OverlayOverrideState : 0; }
    void SetOverlayOverrideState(int32 NewValue) {
        if (HeldObjectComponent.isValid())
            HeldObjectComponent.OverlayOverrideState = NewValue;
    }

    void SetActorLocationAndTargetRotation(FVector NewLocation, FRotator NewRotation) {
        OwnerCharacter.SetActorLocationAndRotation(NewLocation, NewRotation);
        CharacterMovementComp.TargetRotation = NewRotation;
    }

    bool IsWalkable(FHitResult Hit) const { return CharacterMovementComp.IsWalkable(Hit); }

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

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void JumpAction(bool bValue) {
        if (bValue) {
            // Jump Action: Press "Jump Action" to end the ragdoll if ragdolling, stand up if crouching, or jump if standing.
            if (MantleComponent.isValid()) {
                MantleComponent.OnOwnerJumpInput();
            }

            if (CharacterMovementComp.MovementAction == EALSMovementAction::None) {
                if (CharacterMovementComp.MovementState == EALSMovementState::Grounded) {
                    if (CharacterMovementComp.Stance == EALSStance::Standing) {
                        OwnerCharacter.Jump();
                    } else if (CharacterMovementComp.Stance == EALSStance::Crouching) {
                        OwnerCharacter.UnCrouch();
                    }
                } else if (CharacterMovementComp.MovementState == EALSMovementState::Ragdoll) {
                    RagdollComponent.ReplicatedRagdollEnd();
                }
            }
        } else {
            OwnerCharacter.StopJumping();
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void SprintAction(bool bValue) { CharacterMovementComp.SetDesiredGait(bValue ? EALSGait::Sprinting : EALSGait::Running); }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void AimAction(bool bValue) {
        if (bValue) {
            // AimAction: Hold "AimAction" to enter the aiming mode, release to revert back the desired rotation mode.
            CharacterMovementComp.SetRotationMode(EALSRotationMode::Aiming);
        } else {
            auto ViewMode = GetViewMode();
            if (ViewMode == EALSViewMode::ThirdPerson) {
                CharacterMovementComp.SetRotationMode(CharacterMovementComp.DesiredRotationMode);
            } else if (ViewMode == EALSViewMode::FirstPerson) {
                CharacterMovementComp.SetRotationMode(EALSRotationMode::LookingDirection);
            }
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void WalkAction() {
        if (CharacterMovementComp.DesiredGait == EALSGait::Walking) {
            CharacterMovementComp.SetDesiredGait(EALSGait::Running);

        } else if (CharacterMovementComp.DesiredGait == EALSGait::Running) {
            CharacterMovementComp.SetDesiredGait(EALSGait::Walking);
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void ForwardMovementAction(float Value) {
        if (CharacterMovementComp.MovementState == EALSMovementState::Grounded || CharacterMovementComp.MovementState == EALSMovementState::InAir) {
            // Default camera relative movement behavior
            const FRotator DirRotator(0.0f, CharacterMovementComp.AimingRotation.Yaw, 0.0);
            OwnerCharacter.AddMovementInput(DirRotator.ForwardVector, Value);
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void RightMovementAction(float Value) {
        if (CharacterMovementComp.MovementState == EALSMovementState::Grounded || CharacterMovementComp.MovementState == EALSMovementState::InAir) {
            // Default camera relative movement behavior
            const FRotator DirRotator(0.0f, CharacterMovementComp.AimingRotation.Yaw, 0.0);
            OwnerCharacter.AddMovementInput(DirRotator.RightVector, Value);
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void VelocityDirectionAction() {
        // Select Rotation Mode: Switch the desired (default) rotation mode to Velocity or Looking Direction.
        // This will be the mode the character reverts back to when un-aiming
        CharacterMovementComp.SetDesiredRotationMode(EALSRotationMode::VelocityDirection);
        CharacterMovementComp.SetRotationMode(EALSRotationMode::VelocityDirection);
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void LookingDirectionAction() {
        CharacterMovementComp.SetDesiredRotationMode(EALSRotationMode::LookingDirection);
        CharacterMovementComp.SetRotationMode(EALSRotationMode::LookingDirection);
    }

    void RagdollAction() {
        if (RagdollComponent.isValid()) {
            // Ragdoll Action: Press "Ragdoll Action" to toggle the ragdoll state on or off.
            if (GetMovementState() == EALSMovementState::Ragdoll) {
                RagdollComponent.ReplicatedRagdollEnd();
            } else {
                RagdollComponent.ReplicatedRagdollStart();
            }
        }
    }

    void StanceAction() {
        // Stance Action: Press "Stance Action" to toggle Standing / Crouching, double tap to Roll.

        if (CharacterMovementComp.MovementAction != EALSMovementAction::None)
            return;

        if (RollComponent.isValid()) {
            const float PrevStanceInputTime = LastStanceInputTime;
            LastStanceInputTime = World.GetTimeSeconds();

            if (LastStanceInputTime - PrevStanceInputTime <= RollComponent.RollDoubleTapTimeout) {
                RollComponent.Roll(1.15);

                if (CharacterMovementComp.Stance == EALSStance::Standing) {
                    CharacterMovementComp.SetDesiredStance(EALSStance::Crouching);
                } else if (CharacterMovementComp.Stance == EALSStance::Crouching) {
                    CharacterMovementComp.SetDesiredStance(EALSStance::Standing);
                }

                return;
            }
        }

        if (CharacterMovementComp.MovementState == EALSMovementState::Grounded) {
            if (CharacterMovementComp.Stance == EALSStance::Standing) {
                CharacterMovementComp.SetDesiredStance(EALSStance::Crouching);
                OwnerCharacter.Crouch();

            } else if (CharacterMovementComp.Stance == EALSStance::Crouching) {
                CharacterMovementComp.SetDesiredStance(EALSStance::Standing);
                OwnerCharacter.UnCrouch();
            }
        }
    }

    void OnJumped() {
        if (OwnerCharacter.IsLocallyControlled()) {
            EventOnJumped();
        }
        if (OwnerCharacter.HasAuthority()) {
            Multicast_OnJumped();
        }
    }

    UFUNCTION()
    void OnLanded(const FHitResult&in Hit) {
        if (OwnerCharacter.IsLocallyControlled()) {
            EventOnLanded();
        }
        if (OwnerCharacter.HasAuthority()) {
            Multicast_OnLanded();
        }
    }

    UFUNCTION(NetMulticast)
    void Multicast_OnJumped() {
        if (!OwnerCharacter.IsLocallyControlled()) {
            EventOnJumped();
        }
    }

    UFUNCTION(NetMulticast)
    void Multicast_OnLanded() {
        if (!OwnerCharacter.IsLocallyControlled()) {
            EventOnLanded();
        }
    }

    void EventOnJumped() {
        CharacterMovementComp.OnJumped();
        OnJumpedDelegate.Broadcast();
    }

    /** Landed, Jumped, Rolling, Mantling and Ragdoll */
    void EventOnLanded() {
        const float VelZ = Math::Abs(CharacterMovementComp.Velocity.Z);

        if (CheckRagdollOnLand(VelZ)) {
            return;
        } else if (CheckBreakfallOnLand(VelZ)) {
            return;
        } else {
            CharacterMovementComp.OnLanded();
        }
    }

    void OnStartCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { //
        CharacterMovementComp.SetStance(EALSStance::Crouching);
    }

    void OnEndCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { //
        CharacterMovementComp.SetStance(EALSStance::Standing);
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

    UFUNCTION() private void OnMantleStart() { HeldObjectComponent.ClearHeldObject(); }
    UFUNCTION() private void OnMantleEnd() { HeldObjectComponent.UpdateHeldObject(); }

    UFUNCTION()
    private void OnViewModeChanged(EALSViewMode NewViewMode, EALSViewMode OldViewMode) {
        if (NewViewMode == EALSViewMode::ThirdPerson) {
            if (CharacterMovementComp.RotationMode == EALSRotationMode::VelocityDirection || CharacterMovementComp.RotationMode == EALSRotationMode::LookingDirection) {
                // If Third Person, set the rotation mode back to the desired mode.
                CharacterMovementComp.SetRotationMode(CharacterMovementComp.DesiredRotationMode);
            }
        } else if (NewViewMode == EALSViewMode::FirstPerson && CharacterMovementComp.RotationMode == EALSRotationMode::VelocityDirection) {
            // If First Person, set the rotation mode to looking direction if currently in the velocity direction mode.
            CharacterMovementComp.SetRotationMode(EALSRotationMode::LookingDirection);
        }
    }

    void OnMovementModeChanged(EMovementMode NewMovementMode, EMovementMode PrevMovementMode, uint8 NewCustomMode, uint8 PrevCustomMode) {
        // Use the Character Movement Mode changes to set the Movement States to the right values. This allows you to have
        // a custom set of movement states but still use the functionality of the default character movement component.

        if (NewMovementMode == EMovementMode::MOVE_Walking || NewMovementMode == EMovementMode::MOVE_NavWalking) {
            SetMovementState(EALSMovementState::Grounded);
        } else if (NewMovementMode == EMovementMode::MOVE_Falling) {
            SetMovementState(EALSMovementState::InAir);
        }
    }

    UFUNCTION()
    private void OnMovementStateChanged(EALSMovementState NewState, EALSMovementState OldState) {
        if (NewState == EALSMovementState::InAir) {

            if (CharacterMovementComp.MovementAction == EALSMovementAction::None) {
                // If the character enters the air, set the In Air Rotation and uncrouch if crouched.
                CharacterMovementComp.InAirRotation = GetOwner().GetActorRotation();

                if (CharacterMovementComp.Stance == EALSStance::Crouching) {
                    OwnerCharacter.UnCrouch();
                }

            } else if (CharacterMovementComp.MovementAction == EALSMovementAction::Rolling) {
                // If the character is currently rolling, enable the ragdoll.
                RagdollComponent.ReplicatedRagdollStart();
            }
        }

        if (CameraManager.isValid()) {
            CameraManager.OnMovementStateChanged(NewState);
        }
    }

    UFUNCTION()
    private void OnMovementActionChanged(EALSMovementAction NewAction, EALSMovementAction OldAction) {
        // Make the character crouch if performing a roll.
        if (NewAction == EALSMovementAction::Rolling) {
            OwnerCharacter.Crouch();
        }

        if (OldAction == EALSMovementAction::Rolling) {

            if (CharacterMovementComp.DesiredStance == EALSStance::Standing) {
                OwnerCharacter.UnCrouch();
            } else if (CharacterMovementComp.DesiredStance == EALSStance::Crouching) {
                OwnerCharacter.Crouch();
            }
        }

        if (CameraManager.isValid()) {
            CameraManager.OnMovementActionChanged(NewAction);
        }
    }

    UFUNCTION()
    private void OnStanceChanged(EALSStance NewStance, EALSStance PrevStance) {
        if (CameraManager.isValid()) {
            CameraManager.OnStanceChanged(NewStance);
        }
    }

    UFUNCTION()
    private void OnGaitChanged(EALSGait NewGait, EALSGait OldGait) {
        if (CameraManager.isValid()) {
            CameraManager.OnGaitChanged(NewGait);
        }
    }

    UFUNCTION()
    private void OnRotationModeChanged(EALSRotationMode NewRotationMode, EALSRotationMode OldRotationMode) {
        if (CameraManager.isValid()) {

            if (NewRotationMode == EALSRotationMode::VelocityDirection && CameraManager.ViewMode == EALSViewMode::FirstPerson) {
                // If the new rotation mode is Velocity Direction and the character is in First Person,
                // set the viewmode to Third Person.
                CameraManager.SetViewMode(EALSViewMode::ThirdPerson);
            }

            CameraManager.OnRotationModeChanged(NewRotationMode);
        }
    }
}
