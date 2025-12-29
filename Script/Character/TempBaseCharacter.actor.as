event void FEvent_JumpPressed();
event void FEvent_OnJumped();
event void FEvent_RagdollStateChanged(bool bRagdollState);

/*
 * Base character class
 */
UCLASS(Abstract)
class ATempBaseCharacter : ACharacter {

    const FName NAME_FP_Camera("FP_Camera");
    const FName NAME_Pelvis("Pelvis");
    const FName NAME_RagdollPose("RagdollPose");
    const FName NAME_RotationAmount("RotationAmount");
    const FName NAME_YawOffset("YawOffset");
    const FName NAME_pelvis("pelvis");
    const FName NAME_root("root");
    const FName NAME_spine_03("spine_03");

    // -------------------- Properties --------------------

    /* Custom movement component*/
    UPROPERTY(OverrideComponent = CharMoveComp)
    protected UALSCharacterMovementComponent CharacterMovementComp;

    /** Input */

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Replicated, ReplicationCondition = SkipOwner, Category = "ALS|Input")
    protected EALSRotationMode DesiredRotationMode = EALSRotationMode::LookingDirection;

    UPROPERTY(EditAnywhere, Replicated, BlueprintReadWrite, Category = "ALS|Input")
    protected EALSGait DesiredGait = EALSGait::Running;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Replicated, ReplicationCondition = SkipOwner, Category = "ALS|Input")
    protected EALSStance DesiredStance = EALSStance::Standing;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Input", BlueprintReadOnly)
    protected float LookUpDownRate = 1.25f;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Input", BlueprintReadOnly)
    protected float LookLeftRightRate = 1.25f;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Input", BlueprintReadOnly)
    protected float RollDoubleTapTimeout = 0.3f;

    UPROPERTY(Category = "ALS|Input", BlueprintReadOnly)
    protected bool bBreakFall = false;

    UPROPERTY(Category = "ALS|Input", BlueprintReadOnly)
    protected bool bSprintHeld = false;

    /** Camera System */

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Camera System")
    protected float ThirdPersonFOV = 90.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Camera System")
    protected float FirstPersonFOV = 90.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Camera System")
    protected bool bRightShoulder = false;

    /** Movement System */

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "ALS|Movement System")
    protected FDataTableRowHandle MovementModel;

    /** Essential Information */

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    protected FVector Acceleration = FVector::ZeroVector;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    protected bool bIsMoving = false;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    bool bHasMovementInput = false;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    FRotator LastVelocityRotation;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    protected FRotator LastMovementInputRotation;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    protected float Speed = 0.0f;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    protected float MovementInputAmount = 0.0f;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    protected float AimYawRate = 0.0f;

    /** Replicated Essential Information*/

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Essential Information")
    protected float EasedMaxAcceleration = 0.0f;

    UPROPERTY(BlueprintReadOnly, Replicated, ReplicationCondition = SkipOwner, Category = "ALS|Essential Information")
    protected FVector ReplicatedCurrentAcceleration = FVector::ZeroVector;

    UPROPERTY(BlueprintReadOnly, Replicated, ReplicationCondition = SkipOwner, Category = "ALS|Essential Information")
    protected FRotator ReplicatedControlRotation = FRotator::ZeroRotator;

    /** Replicated Skeletal Mesh Information*/
    UPROPERTY(EditAnywhere, BlueprintReadOnly, Replicated, ReplicationCondition = SkipOwner, ReplicatedUsing = OnRep_VisibleMesh, Category = "ALS|Skeletal Mesh")
    protected USkeletalMesh VisibleMesh = nullptr;

    /** State Values */

    // TODO: move to HeldObjectComponent
    UPROPERTY(EditAnywhere, BlueprintReadOnly, Replicated, ReplicationCondition = SkipOwner, ReplicatedUsing = OnRep_OverlayState, Category = "ALS|State Values")
    EALSOverlayState OverlayState = EALSOverlayState::Default;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|State Values")
    protected EALSGroundedEntryState GroundedEntryState;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|State Values")
    EALSMovementState MovementState = EALSMovementState::None;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|State Values")
    protected EALSMovementState PrevMovementState = EALSMovementState::None;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|State Values")
    EALSMovementAction MovementAction = EALSMovementAction::None;

    UPROPERTY(BlueprintReadOnly, Replicated, ReplicationCondition = SkipOwner, ReplicatedUsing = OnRep_RotationMode, Category = "ALS|State Values")
    EALSRotationMode RotationMode = EALSRotationMode::LookingDirection;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|State Values")
    EALSGait Gait = EALSGait::Walking;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "ALS|State Values")
    EALSStance Stance = EALSStance::Standing;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Replicated, ReplicationCondition = SkipOwner, ReplicatedUsing = OnRep_ViewMode, Category = "ALS|State Values")
    EALSViewMode ViewMode = EALSViewMode::ThirdPerson;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|State Values")
    protected int32 OverlayOverrideState = 0;

    /** Movement System */

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Movement System")
    protected FALSMovementStateSettingsTableRow MovementData;

    /** Rotation System */

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Rotation System")
    FRotator TargetRotation = FRotator::ZeroRotator;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Rotation System")
    protected FRotator InAirRotation = FRotator::ZeroRotator;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Rotation System")
    protected float YawOffset = 0.0f;

    /** Breakfall System */

    /** If player hits to the ground with a specified amount of velocity, switch to breakfall state */
    UPROPERTY(BlueprintReadWrite, EditDefaultsOnly, Category = "ALS|Breakfall System")
    protected bool bBreakfallOnLand = true;

    /** If player hits to the ground with an amount of velocity greater than specified value, switch to breakfall state */
    UPROPERTY(BlueprintReadWrite, EditDefaultsOnly, Category = "ALS|Breakfall System", meta = (EditCondition = "bBreakfallOnLand"))
    protected float BreakfallOnLandVelocity = 700.0f;

    /** Ragdoll System */

    /** If the skeleton uses a reversed pelvis bone, flip the calculation operator */
    UPROPERTY(BlueprintReadWrite, EditDefaultsOnly, Category = "ALS|Ragdoll System")
    protected bool bReversedPelvis = false;

    /** If player hits to the ground with a specified amount of velocity, switch to ragdoll state */
    UPROPERTY(BlueprintReadWrite, EditDefaultsOnly, Category = "ALS|Ragdoll System")
    protected bool bRagdollOnLand = false;

    /** If player hits to the ground with an amount of velocity greater than specified value, switch to ragdoll state */
    UPROPERTY(BlueprintReadWrite, EditDefaultsOnly, Category = "ALS|Ragdoll System", meta = (EditCondition = "bRagdollOnLand"))
    protected float RagdollOnLandVelocity = 1000.0;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Ragdoll System")
    protected bool bRagdollOnGround = false;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Ragdoll System")
    protected bool bRagdollFaceUp = false;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Ragdoll System")
    protected FVector LastRagdollVelocity = FVector::ZeroVector;

    UPROPERTY(BlueprintReadOnly, Replicated, Category = "ALS|Ragdoll System")
    protected FVector TargetRagdollLocation = FVector::ZeroVector;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Camera")
    protected UALSPlayerCameraBehaviorAS CameraBehavior;

    // -------------------- Variables --------------------

    /* Server ragdoll pull force storage*/
    protected float ServerRagdollPull = 0.0f;

    /* Dedicated server mesh default visibility based anim tick option*/
    protected EVisibilityBasedAnimTickOption DefVisBasedTickOp;

    protected bool bPreRagdollURO = false;

    /** Cached Variables */

    protected FVector PreviousVelocity = FVector::ZeroVector;

    protected float PreviousAimYaw = 0.0;

    /** Last time the 'first' crouch/roll button is pressed */
    protected float LastStanceInputTime = 0.0;

    /* Timer to manage reset of braking friction factor after on landed event */
    protected FTimerHandle OnLandedFrictionResetTimer;

    /* Smooth out aiming by interping control rotation*/
    protected FRotator AimingRotation = FRotator::ZeroRotator;

    /** We won't use curve based movement and a few other features on networked games */
    protected bool bEnableNetworkOptimizations = false;

    private UDebugComponent ALSDebugComponent = nullptr;

    // -------------------- Defaults --------------------

    default bUseControllerRotationYaw = false;
    default bReplicates = true;
    default SetReplicateMovement(true);

    // -------------------- Functions --------------------
    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        // If we're in networked game, disable curved movement
        bEnableNetworkOptimizations = !System::IsStandalone();

        // Make sure the mesh and animbp update after the CharacterBP to ensure it gets the most recent values.
        Mesh.AddTickPrerequisiteActor(this);

        // Set the Movement Model
        SetMovementModel();

        // Force update states to use the initial desired values.
        ForceUpdateCharacterState();

        if (Stance == EALSStance::Standing) {
            UnCrouch();
        } else if (Stance == EALSStance::Crouching) {
            Crouch();
        }

        // Set default rotation values.
        TargetRotation = GetActorRotation();
        LastVelocityRotation = TargetRotation;
        LastMovementInputRotation = TargetRotation;

        if (Mesh.GetAnimInstance().isValid() && GetLocalRole() == ENetRole::ROLE_SimulatedProxy) {
            Mesh.GetAnimInstance().SetRootMotionMode(ERootMotionMode::IgnoreRootMotion);
        }

        CharacterMovementComp.SetMovementSettings(GetTargetMovementSettings());

        ALSDebugComponent = UDebugComponent::Get(this);
    }

    UFUNCTION(BlueprintOverride)
    void Tick(float DeltaSeconds) {
        // Set required values
        SetEssentialValues(DeltaSeconds);

        if (MovementState == EALSMovementState::Grounded) {
            UpdateCharacterMovement();
            UpdateGroundedRotation(DeltaSeconds);
        } else if (MovementState == EALSMovementState::InAir) {
            UpdateInAirRotation(DeltaSeconds);
        } else if (MovementState == EALSMovementState::Ragdoll) {
            RagdollUpdate(DeltaSeconds);
        }

        // Cache values
        PreviousVelocity = GetVelocity();
        PreviousAimYaw = AimingRotation.Yaw;
    }

    /** Ragdoll System */

    /** Implement on BP to get required get up animation according to character's state */
    UFUNCTION(BlueprintCallable, BlueprintEvent, Category = "ALS|Ragdoll System")
    UAnimMontage GetGetUpAnimation(bool bRagdollFaceUpState) { return nullptr; }

    protected void RagdollStart() {
        if (RagdollStateChangedDelegate.IsBound()) {
            RagdollStateChangedDelegate.Broadcast(true);
        }

        /** When Networked, disables replicate movement reset TargetRagdollLocation and ServerRagdollPull variable
        and if the host is a dedicated server, change character mesh optimisation option to avoid z-location bug*/
        CharacterMovementComp.bIgnoreClientMovementErrorChecksAndCorrection = true;

        if (System::IsDedicatedServer()) {
            DefVisBasedTickOp = Mesh.VisibilityBasedAnimTickOption;
            Mesh.VisibilityBasedAnimTickOption = EVisibilityBasedAnimTickOption::AlwaysTickPoseAndRefreshBones;
        }
        TargetRagdollLocation = Mesh.GetSocketLocation(NAME_Pelvis);
        ServerRagdollPull = 0;

        // Disable URO
        bPreRagdollURO = Mesh.bEnableUpdateRateOptimizations;
        Mesh.bEnableUpdateRateOptimizations = false;

        // Step 1: Clear the Character Movement Mode and set the Movement State to Ragdoll
        CharacterMovementComp.SetMovementMode(EMovementMode::MOVE_None);
        SetMovementState(EALSMovementState::Ragdoll);

        // Step 2: Disable capsule collision and enable mesh physics simulation starting from the pelvis.
        CapsuleComponent.SetCollisionEnabled(ECollisionEnabled::NoCollision);
        Mesh.SetCollisionObjectType(ECollisionChannel::PhysicsBody);
        Mesh.SetCollisionEnabled(ECollisionEnabled::QueryAndPhysics);
        Mesh.SetAllBodiesBelowSimulatePhysics(NAME_Pelvis, true, true);

        // Step 3: Stop any active montages.
        if (Mesh.GetAnimInstance().isValid()) {
            Mesh.GetAnimInstance().Montage_Stop(0.2f);
        }

        // Fixes character mesh is showing default A pose for a split-second just before ragdoll ends in listen server games
        Mesh.SetRagdollAutonomousPoseLock(true);

        SetReplicateMovement(false);
    }

    protected void RagdollEnd() {
        /** Re-enable Replicate Movement and if the host is a dedicated server set mesh visibility based anim
            tick option back to default*/

        if (System::IsDedicatedServer()) {
            Mesh.VisibilityBasedAnimTickOption = DefVisBasedTickOp;
        }

        Mesh.bEnableUpdateRateOptimizations = bPreRagdollURO;

        // Revert back to default settings
        CharacterMovementComp.bIgnoreClientMovementErrorChecksAndCorrection = false;
        Mesh.SetRagdollAutonomousPoseLock(false);
        SetReplicateMovement(true);

        // Step 1: Save a snapshot of the current Ragdoll Pose for use in AnimGraph to blend out of the ragdoll
        if (Mesh.GetAnimInstance().isValid()) {
            Mesh.GetAnimInstance().SavePoseSnapshot(NAME_RagdollPose);
        }

        // Step 2: If the ragdoll is on the ground, set the movement mode to walking and play a Get Up animation.
        // If not, set the movement mode to falling and update the character movement velocity to match the last ragdoll velocity.
        if (bRagdollOnGround) {
            CharacterMovementComp.SetMovementMode(EMovementMode::MOVE_Walking);
            if (Mesh.GetAnimInstance().isValid()) {
                Mesh.GetAnimInstance().Montage_Play(GetGetUpAnimation(bRagdollFaceUp), 1.0f, EMontagePlayReturnType::MontageLength, 0.0f, true);
            }
        } else {
            CharacterMovementComp.SetMovementMode(EMovementMode::MOVE_Falling);
            CharacterMovementComp.Velocity = LastRagdollVelocity;
        }

        // Step 3: Re-Enable capsule collision, and disable physics simulation on the mesh.
        CapsuleComponent.SetCollisionEnabled(ECollisionEnabled::QueryAndPhysics);
        Mesh.SetCollisionObjectType(ECollisionChannel::Pawn);
        Mesh.SetCollisionEnabled(ECollisionEnabled::QueryOnly);
        Mesh.SetAllBodiesSimulatePhysics(false);

        if (RagdollStateChangedDelegate.IsBound()) {
            RagdollStateChangedDelegate.Broadcast(false);
        }
    }

    UFUNCTION(BlueprintCallable, Server, Unreliable, Category = "ALS|Ragdoll System")
    void Server_SetMeshLocationDuringRagdoll(FVector MeshLocation) { TargetRagdollLocation = MeshLocation; }

    /** Character States */

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetMovementState(EALSMovementState NewState, bool bForce = false) {
        if (bForce || MovementState != NewState) {
            PrevMovementState = MovementState;
            MovementState = NewState;
            OnMovementStateChanged(PrevMovementState);
        }
    }

    UFUNCTION(Category = "ALS|Character States")
    EALSMovementState GetMovementState() const { return MovementState; }

    UFUNCTION(Category = "ALS|Character States")
    EALSMovementState GetPrevMovementState() const { return PrevMovementState; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetMovementAction(EALSMovementAction NewAction, bool bForce = false) {
        if (bForce || MovementAction != NewAction) {
            const EALSMovementAction Prev = MovementAction;
            MovementAction = NewAction;
            OnMovementActionChanged(Prev);
        }
    }

    UFUNCTION(Category = "ALS|Character States")
    EALSMovementAction GetMovementAction() const { return MovementAction; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetStance(EALSStance NewStance, bool bForce = false) {
        if (bForce || Stance != NewStance) {
            const EALSStance Prev = Stance;
            Stance = NewStance;
            OnStanceChanged(Prev);
        }
    }

    UFUNCTION(Category = "ALS|Character States")
    EALSStance GetStance() const { return Stance; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetOverlayOverrideState(int32 NewState) { OverlayOverrideState = NewState; }

    UFUNCTION(Category = "ALS|Character States")
    int32 GetOverlayOverrideState() const { return OverlayOverrideState; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetGait(EALSGait NewGait, bool bForce = false) {
        if (bForce || Gait != NewGait) {
            const EALSGait Prev = Gait;
            Gait = NewGait;
            OnGaitChanged(Prev);
        }
    }

    UFUNCTION(Category = "ALS|Character States")
    EALSGait GetGait() const { return Gait; }

    UFUNCTION(Category = "ALS|CharacterStates")
    EALSGait GetDesiredGait() const { return DesiredGait; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetRotationMode(EALSRotationMode NewRotationMode, bool bForce = false) {
        if (bForce || RotationMode != NewRotationMode) {
            const EALSRotationMode Prev = RotationMode;
            RotationMode = NewRotationMode;
            OnRotationModeChanged(Prev);

            if (GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
                Server_SetRotationMode(NewRotationMode, bForce);
            }
        }
    }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Character States")
    void Server_SetRotationMode(EALSRotationMode NewRotationMode, bool bForce) { SetRotationMode(NewRotationMode, bForce); }

    UFUNCTION(Category = "ALS|Character States")
    EALSRotationMode GetRotationMode() const { return RotationMode; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetViewMode(EALSViewMode NewViewMode, bool bForce = false) {
        if (bForce || ViewMode != NewViewMode) {
            const EALSViewMode Prev = ViewMode;
            ViewMode = NewViewMode;
            OnViewModeChanged(Prev);

            if (GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
                Server_SetViewMode(NewViewMode, bForce);
            }
        }
    }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Character States")
    void Server_SetViewMode(EALSViewMode NewViewMode, bool bForce) { SetViewMode(NewViewMode, bForce); }

    UFUNCTION(Category = "ALS|Character States")
    EALSViewMode GetViewMode() const { return ViewMode; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetOverlayState(EALSOverlayState NewState, bool bForce = false) {
        if (bForce || OverlayState != NewState) {
            const EALSOverlayState Prev = OverlayState;
            OverlayState = NewState;
            OnOverlayStateChanged(Prev);

            if (GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
                Server_SetOverlayState(NewState, bForce);
            }
        }
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetGroundedEntryState(EALSGroundedEntryState NewState) { GroundedEntryState = NewState; }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Character States")
    void Server_SetOverlayState(EALSOverlayState NewState, bool bForce) { SetOverlayState(NewState, bForce); }

    UFUNCTION(Category = "ALS|Character States")
    EALSOverlayState GetOverlayState() const { return OverlayState; }

    UFUNCTION(Category = "ALS|Character States")
    EALSGroundedEntryState GetGroundedEntryState() const { return GroundedEntryState; }

    /** Landed, Jumped, Rolling, Mantling and Ragdoll*/
    /** On Landed*/
    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void EventOnLanded() {
        const float VelZ = Math::Abs(CharacterMovementComp.Velocity.Z);

        if (bRagdollOnLand && VelZ > RagdollOnLandVelocity) {
            ReplicatedRagdollStart();
        } else if (bBreakfallOnLand && bHasMovementInput && VelZ >= BreakfallOnLandVelocity) {
            OnBreakfall();
        } else {
            CharacterMovementComp.BrakingFrictionFactor = bHasMovementInput ? 0.5f : 3.0f;

            // After 0.5 secs, reset braking friction factor to zero
            OnLandedFrictionResetTimer = System::SetTimer(this, n"OnLandFrictionReset", 0.5, false);
        }
    }

    UFUNCTION(BlueprintCallable, NetMulticast, Category = "ALS|Character States")
    void Multicast_OnLanded() {
        if (!IsLocallyControlled()) {
            EventOnLanded();
        }
    }

    /** On Jumped*/
    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void EventOnJumped() {
        // Set the new In Air Rotation to the velocity rotation if speed is greater than 100.
        InAirRotation = Speed > 100.0f ? LastVelocityRotation : GetActorRotation();

        OnJumpedDelegate.Broadcast();
    }

    UFUNCTION(BlueprintCallable, NetMulticast, Category = "ALS|Character States")
    void Multicast_OnJumped() {
        if (!IsLocallyControlled()) {
            EventOnJumped();
        }
    }

    /** Rolling Montage Play Replication*/
    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Character States")
    void Server_PlayMontage(UAnimMontage Montage, float PlayRate) {
        if (Mesh.GetAnimInstance().isValid()) {
            Mesh.GetAnimInstance().Montage_Play(Montage, PlayRate);
        }

        ForceNetUpdate();
        Multicast_PlayMontage(Montage, PlayRate);
    }

    UFUNCTION(BlueprintCallable, NetMulticast, Category = "ALS|Character States")
    void Multicast_PlayMontage(UAnimMontage Montage, float PlayRate) {
        if (Mesh.GetAnimInstance().isValid() && !IsLocallyControlled()) {
            Mesh.GetAnimInstance().Montage_Play(Montage, PlayRate);
        }
    }

    /** Ragdolling*/
    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void ReplicatedRagdollStart() {
        if (HasAuthority()) {
            Multicast_RagdollStart();
        } else {
            Server_RagdollStart();
        }
    }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Character States")
    void Server_RagdollStart() { Multicast_RagdollStart(); }

    UFUNCTION(BlueprintCallable, NetMulticast, Category = "ALS|Character States")
    void Multicast_RagdollStart() { RagdollStart(); }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void ReplicatedRagdollEnd() {
        if (HasAuthority()) {
            Multicast_RagdollEnd(GetActorLocation());
        } else {
            Server_RagdollEnd(GetActorLocation());
        }
    }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Character States")
    void Server_RagdollEnd(FVector CharacterLocation) { Multicast_RagdollEnd(CharacterLocation); }

    UFUNCTION(BlueprintCallable, NetMulticast, Category = "ALS|Character States")
    void Multicast_RagdollEnd(FVector CharacterLocation) { RagdollEnd(); }

    /** Input */

    UPROPERTY(Category = "ALS|Input")
    FEvent_JumpPressed JumpPressedDelegate;

    UPROPERTY(Category = "ALS|Input")
    FEvent_OnJumped OnJumpedDelegate;

    UPROPERTY(Category = "ALS|Input")
    FEvent_RagdollStateChanged RagdollStateChangedDelegate;

    UFUNCTION(Category = "ALS|Input")
    EALSStance GetDesiredStance() const { return DesiredStance; }

    UFUNCTION(Category = "ALS|Input")
    void SetDesiredStance(EALSStance NewStance) {
        DesiredStance = NewStance;
        if (GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
            Server_SetDesiredStance(NewStance);
        }
    }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Input")
    void Server_SetDesiredStance(EALSStance NewStance) { SetDesiredStance(NewStance); }

    UFUNCTION(BlueprintCallable, Category = "ALS|Character States")
    void SetDesiredGait(EALSGait NewGait) {
        DesiredGait = NewGait;
        if (GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
            Server_SetDesiredGait(NewGait);
        }
    }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Character States")
    void Server_SetDesiredGait(EALSGait NewGait) { SetDesiredGait(NewGait); }

    UFUNCTION(Category = "ALS|Input")
    EALSRotationMode GetDesiredRotationMode() const { return DesiredRotationMode; }

    UFUNCTION(Category = "ALS|Input")
    void SetDesiredRotationMode(EALSRotationMode NewRotMode) {
        DesiredRotationMode = NewRotMode;
        if (GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
            Server_SetDesiredRotationMode(NewRotMode);
        }
    }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Character States")
    void Server_SetDesiredRotationMode(EALSRotationMode NewRotMode) { SetDesiredRotationMode(NewRotMode); }

    /** Rotation System */

    UFUNCTION(BlueprintCallable, Category = "ALS|Rotation System")
    void SetActorLocationAndTargetRotation(FVector NewLocation, FRotator NewRotation) {
        SetActorLocationAndRotation(NewLocation, NewRotation);
        TargetRotation = NewRotation;
    }

    /** Movement System */

    UFUNCTION(Category = "ALS|Movement System")
    bool HasMovementInput() const { return bHasMovementInput; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Movement System")
    FALSMovementSettings GetTargetMovementSettings() const {
        if (RotationMode == EALSRotationMode::VelocityDirection) {

            if (Stance == EALSStance::Standing) {
                return MovementData.VelocityDirection.Standing;
            }
            if (Stance == EALSStance::Crouching) {
                return MovementData.VelocityDirection.Crouching;
            }

        } else if (RotationMode == EALSRotationMode::LookingDirection) {

            if (Stance == EALSStance::Standing) {
                return MovementData.LookingDirection.Standing;
            }
            if (Stance == EALSStance::Crouching) {
                return MovementData.LookingDirection.Crouching;
            }

        } else if (RotationMode == EALSRotationMode::Aiming) {

            if (Stance == EALSStance::Standing) {
                return MovementData.Aiming.Standing;
            }
            if (Stance == EALSStance::Crouching) {
                return MovementData.Aiming.Crouching;
            }
        }

        // Default to velocity dir standing
        return MovementData.VelocityDirection.Standing;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Movement System")
    EALSGait GetAllowedGait() const {
        // Calculate the Allowed Gait. This represents the maximum Gait the character is currently allowed to be in,
        // and can be determined by the desired gait, the rotation mode, the stance, etc. For example,
        // if you wanted to force the character into a walking state while indoors, this could be done here.

        if (Stance == EALSStance::Standing && RotationMode != EALSRotationMode::Aiming) {
            if (DesiredGait == EALSGait::Sprinting) {
                return CanSprint() ? EALSGait::Sprinting : EALSGait::Running;
            }
            return DesiredGait;
        }

        // Crouching stance & Aiming rot mode has same behaviour

        if (DesiredGait == EALSGait::Sprinting) {
            return EALSGait::Running;
        }

        return DesiredGait;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Movement System")
    EALSGait GetActualGait(EALSGait AllowedGait) const {
        // Get the Actual Gait. This is calculated by the actual movement of the character, and so it can be different
        // from the desired gait or allowed gait. For instance, if the Allowed Gait becomes walking,
        // the Actual gait will still be running until the character decelerates to the walking speed.

        const float LocWalkSpeed = CharacterMovementComp.CurrentMovementSettings.WalkSpeed;
        const float LocRunSpeed = CharacterMovementComp.CurrentMovementSettings.RunSpeed;

        if (Speed > LocRunSpeed + 10.0f) {
            if (AllowedGait == EALSGait::Sprinting) {
                return EALSGait::Sprinting;
            }
            return EALSGait::Running;
        }

        if (Speed >= LocWalkSpeed + 10.0f) {
            return EALSGait::Running;
        }

        return EALSGait::Walking;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Movement System")
    bool CanSprint() const {
        // Determine if the character is currently able to sprint based on the Rotation mode and current acceleration
        // (input) rotation. If the character is in the Looking Rotation mode, only allow sprinting if there is full
        // movement input and it is faced forward relative to the camera + or - 50 degrees.

        if (!bHasMovementInput || RotationMode == EALSRotationMode::Aiming) {
            return false;
        }

        const bool bValidInputAmount = MovementInputAmount > 0.9f;

        if (RotationMode == EALSRotationMode::VelocityDirection) {
            return bValidInputAmount;
        }

        if (RotationMode == EALSRotationMode::LookingDirection) {
            const FRotator AccRot = ReplicatedCurrentAcceleration.ToOrientationRotator();
            FRotator Delta = AccRot - AimingRotation;
            Delta.Normalize();

            return bValidInputAmount && Math::Abs(Delta.Yaw) < 50.0f;
        }

        return false;
    }

    /** BP implementable function that called when Breakfall starts */
    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Movement System")
    void OnBreakfall() { Replicated_PlayMontage(GetRollAnimation(), 1.35); }

    /** BP implementable function that called when A Montage starts, e.g. during rolling */
    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Movement System")
    void Replicated_PlayMontage(UAnimMontage Montage, float PlayRate) {
        // Roll: Simply play a Root Motion Montage.
        if (Mesh.GetAnimInstance().isValid()) {
            Mesh.GetAnimInstance().Montage_Play(Montage, PlayRate);

            Server_PlayMontage(Montage, PlayRate);
        }
    }

    /** Implement on BP to get required roll animation according to character's state */
    UFUNCTION(BlueprintCallable, BlueprintEvent, Category = "ALS|Movement System")
    UAnimMontage GetRollAnimation() { return nullptr; }

    /** Utility */

    UFUNCTION(BlueprintCallable, Category = "ALS|Utility")
    float GetAnimCurveValue(FName CurveName) const {
        if (Mesh.GetAnimInstance().isValid()) {
            return Mesh.GetAnimInstance().GetCurveValue(CurveName);
        }

        return 0.0;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Utility")
    void SetVisibleMesh(USkeletalMesh NewVisibleMesh) {
        if (VisibleMesh != NewVisibleMesh) {
            const USkeletalMesh Prev = VisibleMesh;
            VisibleMesh = NewVisibleMesh;
            OnVisibleMeshChanged(Prev);

            if (GetLocalRole() != ENetRole::ROLE_Authority) {
                Server_SetVisibleMesh(NewVisibleMesh);
            }
        }
    }

    UFUNCTION(BlueprintCallable, Server, Category = "ALS|Utility")
    void Server_SetVisibleMesh(USkeletalMesh NewVisibleMesh) { SetVisibleMesh(NewVisibleMesh); }

    /** Camera System */

    UFUNCTION(Category = "ALS|Camera System")
    bool IsRightShoulder() const { return bRightShoulder; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Camera System")
    void SetRightShoulder(bool bNewRightShoulder) {
        bRightShoulder = bNewRightShoulder;
        if (CameraBehavior.isValid()) {
            CameraBehavior.bRightShoulder = bRightShoulder;
        }
    }

    ECollisionChannel GetThirdPersonTraceParams(FVector& TraceOrigin, float& TraceRadius) {
        TraceOrigin = GetActorLocation();
        TraceRadius = 10.0;

        return ECollisionChannel::ECC_Visibility;
    }

    FTransform GetThirdPersonPivotTarget() { return GetActorTransform(); }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Camera System")
    FVector GetFirstPersonCameraTarget() { return Mesh.GetSocketLocation(NAME_FP_Camera); }

    UFUNCTION(BlueprintCallable, Category = "ALS|Camera System")
    void GetCameraParameters(float& TPFOVOut, float& FPFOVOut, bool& bRightShoulderOut) const {
        TPFOVOut = ThirdPersonFOV;
        FPFOVOut = FirstPersonFOV;
        bRightShoulderOut = bRightShoulder;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Camera System")
    void SetCameraBehavior(UALSPlayerCameraBehaviorAS CamBeh) { CameraBehavior = CamBeh; }

    /** Essential Information Getters/Setters */

    UFUNCTION(Category = "ALS|Essential Information")
    FVector GetAcceleration() const { return Acceleration; }

    UFUNCTION(Category = "ALS|Essential Information")
    bool IsMoving() const { return bIsMoving; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Essential Information")
    FVector GetMovementInput() const { return ReplicatedCurrentAcceleration; }

    UFUNCTION(Category = "ALS|Essential Information")
    float GetMovementInputAmount() const { return MovementInputAmount; }

    UFUNCTION(Category = "ALS|Essential Information")
    float GetSpeed() const { return Speed; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Essential Information")
    FRotator GetAimingRotation() const { return AimingRotation; }

    UFUNCTION(Category = "ALS|Essential Information")
    float GetAimYawRate() const { return AimYawRate; }

    /** Input */

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void ForwardMovementAction(float Value) {
        if (MovementState == EALSMovementState::Grounded || MovementState == EALSMovementState::InAir) {
            // Default camera relative movement behavior
            const FRotator DirRotator(0.0f, AimingRotation.Yaw, 0.0);
            AddMovementInput(DirRotator.ForwardVector, Value);
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void RightMovementAction(float Value) {
        if (MovementState == EALSMovementState::Grounded || MovementState == EALSMovementState::InAir) {
            // Default camera relative movement behavior
            const FRotator DirRotator(0.0f, AimingRotation.Yaw, 0.0);
            AddMovementInput(DirRotator.RightVector, Value);
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void CameraUpAction(float Value) { AddControllerPitchInput(LookUpDownRate * Value); }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void CameraRightAction(float Value) { AddControllerYawInput(LookLeftRightRate * Value); }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void JumpAction(bool bValue) {
        if (bValue) {
            // Jump Action: Press "Jump Action" to end the ragdoll if ragdolling, stand up if crouching, or jump if standing.
            if (JumpPressedDelegate.IsBound()) {
                JumpPressedDelegate.Broadcast();
            }

            if (MovementAction == EALSMovementAction::None) {
                if (MovementState == EALSMovementState::Grounded) {
                    if (Stance == EALSStance::Standing) {
                        Jump();
                    } else if (Stance == EALSStance::Crouching) {
                        UnCrouch();
                    }
                } else if (MovementState == EALSMovementState::Ragdoll) {
                    ReplicatedRagdollEnd();
                }
            }
        } else {
            StopJumping();
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void SprintAction(bool bValue) { SetDesiredGait(bValue ? EALSGait::Sprinting : EALSGait::Running); }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void AimAction(bool bValue) {
        if (bValue) {
            // AimAction: Hold "AimAction" to enter the aiming mode, release to revert back the desired rotation mode.
            SetRotationMode(EALSRotationMode::Aiming);
        } else {
            if (ViewMode == EALSViewMode::ThirdPerson) {
                SetRotationMode(DesiredRotationMode);
            } else if (ViewMode == EALSViewMode::FirstPerson) {
                SetRotationMode(EALSRotationMode::LookingDirection);
            }
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void CameraTapAction() {
        if (ViewMode == EALSViewMode::FirstPerson) {
            // Don't swap shoulders on first person mode
            return;
        }
        // Switch shoulders
        SetRightShoulder(!bRightShoulder);
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void CameraHeldAction() {
        // Switch camera mode
        if (ViewMode == EALSViewMode::FirstPerson) {
            SetViewMode(EALSViewMode::ThirdPerson);

        } else if (ViewMode == EALSViewMode::ThirdPerson) {
            SetViewMode(EALSViewMode::FirstPerson);
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void StanceAction() {
        // Stance Action: Press "Stance Action" to toggle Standing / Crouching, double tap to Roll.

        if (MovementAction != EALSMovementAction::None) {
            return;
        }

        const float PrevStanceInputTime = LastStanceInputTime;
        LastStanceInputTime = World.GetTimeSeconds();

        if (LastStanceInputTime - PrevStanceInputTime <= RollDoubleTapTimeout) {
            // Roll
            Replicated_PlayMontage(GetRollAnimation(), 1.15);

            if (Stance == EALSStance::Standing) {
                SetDesiredStance(EALSStance::Crouching);
            } else if (Stance == EALSStance::Crouching) {
                SetDesiredStance(EALSStance::Standing);
            }
            return;
        }

        if (MovementState == EALSMovementState::Grounded) {
            if (Stance == EALSStance::Standing) {
                SetDesiredStance(EALSStance::Crouching);
                Crouch();

            } else if (Stance == EALSStance::Crouching) {
                SetDesiredStance(EALSStance::Standing);
                UnCrouch();
            }
        }

        // Notice: MovementState == EALSMovementState::InAir case is removed
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void WalkAction() {
        if (DesiredGait == EALSGait::Walking) {
            SetDesiredGait(EALSGait::Running);

        } else if (DesiredGait == EALSGait::Running) {
            SetDesiredGait(EALSGait::Walking);
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void RagdollAction() {
        // Ragdoll Action: Press "Ragdoll Action" to toggle the ragdoll state on or off.

        if (GetMovementState() == EALSMovementState::Ragdoll) {
            ReplicatedRagdollEnd();
        } else {
            ReplicatedRagdollStart();
        }
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void VelocityDirectionAction() {
        // Select Rotation Mode: Switch the desired (default) rotation mode to Velocity or Looking Direction.
        // This will be the mode the character reverts back to when un-aiming
        SetDesiredRotationMode(EALSRotationMode::VelocityDirection);
        SetRotationMode(EALSRotationMode::VelocityDirection);
    }

    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Input")
    void LookingDirectionAction() {
        SetDesiredRotationMode(EALSRotationMode::LookingDirection);
        SetRotationMode(EALSRotationMode::LookingDirection);
    }

    /** Ragdoll System */

    protected void RagdollUpdate(float DeltaTime) {
        Mesh.SetRagdollAutonomousPoseLock(false);

        // Set the Last Ragdoll Velocity.
        const FVector NewRagdollVel = Mesh.GetPhysicsLinearVelocity(NAME_root);
        LastRagdollVelocity = (NewRagdollVel != FVector::ZeroVector || IsLocallyControlled()) ? NewRagdollVel : LastRagdollVelocity / 2;

        // Use the Ragdoll Velocity to scale the ragdoll's joint strength for physical animation.
        const float SpringValue = Math::GetMappedRangeValueClamped(FVector2D(0.0f, 1000.0), FVector2D(0.0f, 25000.0), LastRagdollVelocity.Size());
        Mesh.SetAllMotorsAngularDriveParams(SpringValue, 0.0f, 0.0f, false);

        // Disable Gravity if falling faster than -4000 to prevent continual acceleration.
        // This also prevents the ragdoll from going through the floor.
        const bool bEnableGrav = LastRagdollVelocity.Z > -4000.0f;
        Mesh.SetEnableGravity(bEnableGrav);

        // Update the Actor location to follow the ragdoll.
        SetActorLocationDuringRagdoll(DeltaTime);
    }

    protected void SetActorLocationDuringRagdoll(float DeltaTime) {
        if (IsLocallyControlled()) {
            // Set the pelvis as the target location.
            TargetRagdollLocation = Mesh.GetSocketLocation(NAME_Pelvis);
            if (!HasAuthority()) {
                Server_SetMeshLocationDuringRagdoll(TargetRagdollLocation);
            }
        }

        // Determine whether the ragdoll is facing up or down and set the target rotation accordingly.
        const FRotator PelvisRot = Mesh.GetSocketRotation(NAME_Pelvis);

        if (bReversedPelvis) {
            bRagdollFaceUp = PelvisRot.Roll > 0.0f;
        } else {
            bRagdollFaceUp = PelvisRot.Roll < 0.0f;
        }

        const FRotator TargetRagdollRotation(0.0f, bRagdollFaceUp ? PelvisRot.Yaw - 180.0f : PelvisRot.Yaw, 0.0f);

        // Trace downward from the target location to offset the target location,
        // preventing the lower half of the capsule from going through the floor when the ragdoll is laying on the ground.
        const FVector TraceVect(TargetRagdollLocation.X, TargetRagdollLocation.Y, TargetRagdollLocation.Z - CapsuleComponent.GetScaledCapsuleHalfHeight());

        FCollisionQueryParams Params;
        Params.AddIgnoredActor(this);

        FHitResult HitResult;
        const bool bHit = System::LineTraceSingleByChannel(HitResult, TargetRagdollLocation, TraceVect, ECollisionChannel::ECC_Visibility, Params);

        if (ALSDebugComponent.isValid() && ALSDebugComponent.bShowTraces) {
            DebugUtils::DrawDebugLineTraceSingle(TargetRagdollLocation, TraceVect, EDrawDebugTrace::ForOneFrame, bHit, HitResult, FLinearColor::Red, FLinearColor::Green, 1.0f);
        }

        bRagdollOnGround = HitResult.isValidBlockingHit();
        FVector NewRagdollLoc = TargetRagdollLocation;

        if (bRagdollOnGround) {
            const float ImpactDistZ = Math::Abs(HitResult.ImpactPoint.Z - HitResult.TraceStart.Z);
            NewRagdollLoc.Z += CapsuleComponent.GetScaledCapsuleHalfHeight() - ImpactDistZ + 2.0f;
        }

        if (!IsLocallyControlled()) {
            ServerRagdollPull = Math::FInterpTo(ServerRagdollPull, 750.0f, DeltaTime, 0.6f);
            float RagdollSpeed = FVector(LastRagdollVelocity.X, LastRagdollVelocity.Y, 0).Size();
            FName RagdollSocketPullName = RagdollSpeed > 300 ? NAME_spine_03 : NAME_pelvis;
            Mesh.AddForce((TargetRagdollLocation - Mesh.GetSocketLocation(RagdollSocketPullName)) * ServerRagdollPull, RagdollSocketPullName, true);
        }

        SetActorLocationAndTargetRotation(bRagdollOnGround ? NewRagdollLoc : TargetRagdollLocation, TargetRagdollRotation);
    }

    UFUNCTION(BlueprintOverride)
    protected void OnMovementModeChanged(EMovementMode PrevMovementMode, EMovementMode NewMovementMode, uint8 PrevCustomMode, uint8 NewCustomMode) {
        // Use the Character Movement Mode changes to set the Movement States to the right values. This allows you to have
        // a custom set of movement states but still use the functionality of the default character movement component.

        if (CharacterMovementComp.MovementMode == EMovementMode::MOVE_Walking || CharacterMovementComp.MovementMode == EMovementMode::MOVE_NavWalking) {
            SetMovementState(EALSMovementState::Grounded);
        } else if (CharacterMovementComp.MovementMode == EMovementMode::MOVE_Falling) {
            SetMovementState(EALSMovementState::InAir);
        }
    }

    protected void OnMovementStateChanged(EALSMovementState PreviousState) {
        if (MovementState == EALSMovementState::InAir) {

            if (MovementAction == EALSMovementAction::None) {
                // If the character enters the air, set the In Air Rotation and uncrouch if crouched.
                InAirRotation = GetActorRotation();

                if (Stance == EALSStance::Crouching) {
                    UnCrouch();
                }

            } else if (MovementAction == EALSMovementAction::Rolling) {
                // If the character is currently rolling, enable the ragdoll.
                ReplicatedRagdollStart();
            }
        }

        if (CameraBehavior.isValid()) {
            CameraBehavior.MovementState = MovementState;
        }
    }

    protected void OnMovementActionChanged(EALSMovementAction PreviousAction) {
        // Make the character crouch if performing a roll.
        if (MovementAction == EALSMovementAction::Rolling) {
            Crouch();
        }

        if (PreviousAction == EALSMovementAction::Rolling) {

            if (DesiredStance == EALSStance::Standing) {
                UnCrouch();
            } else if (DesiredStance == EALSStance::Crouching) {
                Crouch();
            }
        }

        if (CameraBehavior.isValid()) {
            CameraBehavior.MovementAction = MovementAction;
        }
    }

    protected void OnStanceChanged(EALSStance PreviousStance) {
        if (CameraBehavior.isValid()) {
            CameraBehavior.Stance = Stance;
        }

        CharacterMovementComp.SetMovementSettings(GetTargetMovementSettings());
    }

    protected void OnRotationModeChanged(EALSRotationMode PreviousRotationMode) {
        if (RotationMode == EALSRotationMode::VelocityDirection && ViewMode == EALSViewMode::FirstPerson) {
            // If the new rotation mode is Velocity Direction and the character is in First Person,
            // set the viewmode to Third Person.
            SetViewMode(EALSViewMode::ThirdPerson);
        }

        if (CameraBehavior.isValid()) {
            CameraBehavior.SetRotationMode(RotationMode);
        }

        CharacterMovementComp.SetMovementSettings(GetTargetMovementSettings());
    }

    protected void OnGaitChanged(EALSGait PreviousGait) {
        if (CameraBehavior.isValid()) {
            CameraBehavior.Gait = Gait;
        }
    }

    protected void OnViewModeChanged(EALSViewMode PreviousViewMode) {
        if (ViewMode == EALSViewMode::ThirdPerson) {
            if (RotationMode == EALSRotationMode::VelocityDirection || RotationMode == EALSRotationMode::LookingDirection) {
                // If Third Person, set the rotation mode back to the desired mode.
                SetRotationMode(DesiredRotationMode);
            }
        } else if (ViewMode == EALSViewMode::FirstPerson && RotationMode == EALSRotationMode::VelocityDirection) {
            // If First Person, set the rotation mode to looking direction if currently in the velocity direction mode.
            SetRotationMode(EALSRotationMode::LookingDirection);
        }

        if (CameraBehavior.isValid()) {
            CameraBehavior.ViewMode = ViewMode;
        }
    }

    protected void OnOverlayStateChanged(EALSOverlayState PreviousState) { /* empty */ }

    protected void OnVisibleMeshChanged(const USkeletalMesh PreviousSkeletalMesh) {
        // Update the Skeletal Mesh before we update materials and anim bp variables
        Mesh.SetSkeletalMeshAsset(VisibleMesh);

        // Reset materials to their new mesh defaults
        if (Mesh != nullptr) {
            for (int32 MaterialIndex = 0; MaterialIndex < Mesh.GetNumMaterials(); ++MaterialIndex) {
                Mesh.SetMaterial(MaterialIndex, nullptr);
            }
        }

        // Force set variables. This ensures anim instance & character stay synchronized on mesh changes
        ForceUpdateCharacterState();
    }

    UFUNCTION(BlueprintOverride)
    protected void OnStartCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { SetStance(EALSStance::Crouching); }

    UFUNCTION(BlueprintOverride)
    protected void OnEndCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { SetStance(EALSStance::Standing); }

    UFUNCTION(BlueprintOverride)
    protected void OnJumped() {
        if (IsLocallyControlled()) {
            EventOnJumped();
        }
        if (HasAuthority()) {
            Multicast_OnJumped();
        }
    }

    UFUNCTION(BlueprintOverride)
    protected void OnLanded(FHitResult Hit) {
        if (IsLocallyControlled()) {
            EventOnLanded();
        }
        if (HasAuthority()) {
            Multicast_OnLanded();
        }
    }

    UFUNCTION()
    protected void OnLandFrictionReset() {
        // Reset the braking friction
        CharacterMovementComp.BrakingFrictionFactor = 0.0f;
    }

    protected void SetEssentialValues(float DeltaTime) {
        if (GetLocalRole() != ENetRole::ROLE_SimulatedProxy) {
            ReplicatedCurrentAcceleration = CharacterMovementComp.GetCurrentAcceleration();
            ReplicatedControlRotation = GetControlRotation();
            EasedMaxAcceleration = CharacterMovementComp.GetMaxAcceleration();
        } else {
            EasedMaxAcceleration = CharacterMovementComp.GetMaxAcceleration() != 0 ? CharacterMovementComp.GetMaxAcceleration() : EasedMaxAcceleration / 2;
        }

        // Interp AimingRotation to current control rotation for smooth character rotation movement. Decrease InterpSpeed
        // for slower but smoother movement.
        AimingRotation = Math::RInterpTo(AimingRotation, ReplicatedControlRotation, DeltaTime, 30);

        // These values represent how the capsule is moving as well as how it wants to move, and therefore are essential
        // for any data driven animation system. They are also used throughout the system for various functions,
        // so I found it is easiest to manage them all in one place.

        const FVector CurrentVel = GetVelocity();

        // Set the amount of Acceleration.
        const FVector NewAcceleration = (CurrentVel - PreviousVelocity) / DeltaTime;
        Acceleration = NewAcceleration.IsNearlyZero(KINDA_SMALL_NUMBER) || IsLocallyControlled() ? NewAcceleration : Acceleration / 2;

        // Determine if the character is moving by getting it's speed. The Speed equals the length of the horizontal (x y)
        // velocity, so it does not take vertical movement into account. If the character is moving, update the last
        // velocity rotation. This value is saved because it might be useful to know the last orientation of movement
        // even after the character has stopped.
        Speed = CurrentVel.Size2D();
        bIsMoving = Speed > 1.0f;
        if (bIsMoving) {
            LastVelocityRotation = CurrentVel.ToOrientationRotator();
        }

        // Determine if the character has movement input by getting its movement input amount.
        // The Movement Input Amount is equal to the current acceleration divided by the max acceleration so that
        // it has a range of 0-1, 1 being the maximum possible amount of input, and 0 being none.
        // If the character has movement input, update the Last Movement Input Rotation.
        MovementInputAmount = ReplicatedCurrentAcceleration.Size() / EasedMaxAcceleration;
        bHasMovementInput = MovementInputAmount > 0.0f;
        if (bHasMovementInput) {
            LastMovementInputRotation = ReplicatedCurrentAcceleration.ToOrientationRotator();
        }

        // Set the Aim Yaw rate by comparing the current and previous Aim Yaw value, divided by Delta Seconds.
        // This represents the speed the camera is rotating left to right.
        AimYawRate = Math::Abs((AimingRotation.Yaw - PreviousAimYaw) / DeltaTime);
    }

    protected void UpdateCharacterMovement() {
        // Set the Allowed Gait
        const EALSGait AllowedGait = GetAllowedGait();

        // Determine the Actual Gait. If it is different from the current Gait, Set the new Gait Event.
        const EALSGait ActualGait = GetActualGait(AllowedGait);

        if (ActualGait != Gait) {
            SetGait(ActualGait);
        }

        // Update the Character Max Walk Speed to the configured speeds based on the currently Allowed Gait.
        CharacterMovementComp.SetAllowedGait(AllowedGait);
    }

    protected void UpdateGroundedRotation(float DeltaTime) {
        if (MovementAction == EALSMovementAction::None) {

            const bool bCanUpdateMovingRot = ((bIsMoving && bHasMovementInput) || Speed > 150.0f) && !HasAnyRootMotion();
            if (bCanUpdateMovingRot) {

                const float GroundedRotationRate = CalculateGroundedRotationRate();
                if (RotationMode == EALSRotationMode::VelocityDirection) {
                    // Velocity Direction Rotation
                    SmoothCharacterRotation(FRotator(0.0f, LastVelocityRotation.Yaw, 0.0), 800.0f, GroundedRotationRate, DeltaTime);

                } else if (RotationMode == EALSRotationMode::LookingDirection) {

                    // Looking Direction Rotation
                    float YawValue;
                    if (Gait == EALSGait::Sprinting) {
                        YawValue = LastVelocityRotation.Yaw;
                    } else {

                        // Walking or Running..
                        const float YawOffsetCurveVal = GetAnimCurveValue(NAME_YawOffset);
                        YawValue = AimingRotation.Yaw + YawOffsetCurveVal;
                    }

                    SmoothCharacterRotation(FRotator(0.0f, YawValue, 0.0), 500.0f, GroundedRotationRate, DeltaTime);

                } else if (RotationMode == EALSRotationMode::Aiming) {

                    const float ControlYaw = AimingRotation.Yaw;
                    SmoothCharacterRotation(FRotator(0.0f, ControlYaw, 0.0), 1000.0f, 20.0f, DeltaTime);
                }
            } else {
                // Not Moving

                if ((ViewMode == EALSViewMode::ThirdPerson && RotationMode == EALSRotationMode::Aiming) || ViewMode == EALSViewMode::FirstPerson) {
                    LimitRotation(-100.0f, 100.0f, 20.0f, DeltaTime);
                }

                // Apply the RotationAmount curve from Turn In Place Animations.
                // The Rotation Amount curve defines how much rotation should be applied each frame,
                // and is calculated for animations that are animated at 30fps.

                const float RotAmountCurve = GetAnimCurveValue(NAME_RotationAmount);

                if (Math::Abs(RotAmountCurve) > 0.001f) {

                    if (GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
                        TargetRotation.Yaw = KismetMath::NormalizeAxis(TargetRotation.Yaw + (RotAmountCurve * (DeltaTime / (1.0f / 30.0f))));
                        SetActorRotation(TargetRotation);

                    } else {
                        AddActorWorldRotation(FRotator(0, RotAmountCurve * (DeltaTime / (1.0f / 30.0f)), 0));
                    }
                    TargetRotation = GetActorRotation();
                }
            }
        } else if (MovementAction == EALSMovementAction::Rolling) {

            // Rolling Rotation (Not allowed on networked games)
            if (!bEnableNetworkOptimizations && bHasMovementInput) {
                SmoothCharacterRotation(FRotator(0.0f, LastMovementInputRotation.Yaw, 0.0), 0.0f, 2.0f, DeltaTime);
            }
        }

        // Other actions are ignored...
    }

    protected void UpdateInAirRotation(float DeltaTime) {
        if (RotationMode == EALSRotationMode::VelocityDirection || RotationMode == EALSRotationMode::LookingDirection) {
            // Velocity / Looking Direction Rotation
            SmoothCharacterRotation(FRotator(0.0f, InAirRotation.Yaw, 0.0), 0.0f, 5.0f, DeltaTime);

        } else if (RotationMode == EALSRotationMode::Aiming) {
            // Aiming Rotation
            SmoothCharacterRotation(FRotator(0.0f, AimingRotation.Yaw, 0.0), 0.0f, 15.0f, DeltaTime);
            InAirRotation = GetActorRotation();
        }
    }

    /** Utils */

    protected void SmoothCharacterRotation(FRotator Target, float TargetInterpSpeed, float ActorInterpSpeed, float DeltaTime) {
        // Interpolate the Target Rotation for extra smooth rotation behavior
        TargetRotation = Math::RInterpConstantTo(TargetRotation, Target, DeltaTime, TargetInterpSpeed);
        SetActorRotation(Math::RInterpTo(GetActorRotation(), TargetRotation, DeltaTime, ActorInterpSpeed));
    }

    protected float CalculateGroundedRotationRate() const {
        // Calculate the rotation rate by using the current Rotation Rate Curve in the Movement Settings.
        // Using the curve in conjunction with the mapped speed gives you a high level of control over the rotation
        // rates for each speed. Increase the speed if the camera is rotating quickly for more responsive rotation.

        const float MappedSpeedVal = CharacterMovementComp.GetMappedSpeed();
        const float CurveVal = CharacterMovementComp.CurrentMovementSettings.RotationRateCurve.GetFloatValue(MappedSpeedVal);
        const float ClampedAimYawRate = Math::GetMappedRangeValueClamped(FVector2D(0.0f, 300.0), FVector2D(1.0f, 3.0), AimYawRate);

        return CurveVal * ClampedAimYawRate;
    }

    protected void LimitRotation(float AimYawMin, float AimYawMax, float InterpSpeed, float DeltaTime) {
        // Prevent the character from rotating past a certain angle.
        FRotator Delta = AimingRotation - GetActorRotation();
        Delta.Normalize();
        const float RangeVal = Delta.Yaw;

        if (RangeVal < AimYawMin || RangeVal > AimYawMax) {
            const float ControlRotYaw = AimingRotation.Yaw;
            const float TargetYaw = ControlRotYaw + (RangeVal > 0.0f ? AimYawMin : AimYawMax);
            SmoothCharacterRotation(FRotator(0.0f, TargetYaw, 0.0), 0.0f, InterpSpeed, DeltaTime);
        }
    }

    protected void SetMovementModel() {
        FALSMovementStateSettingsTableRow OutRow;
        bool bFound = MovementModel.DataTable.FindRow(MovementModel.RowName, OutRow);
        check(bFound);

        MovementData = OutRow;
    }

    protected void ForceUpdateCharacterState() {
        SetGait(DesiredGait, true);
        SetStance(DesiredStance, true);
        SetRotationMode(DesiredRotationMode, true);
        SetViewMode(ViewMode, true);
        SetOverlayState(OverlayState, true);
        SetMovementState(MovementState, true);
        SetMovementAction(MovementAction, true);
    }

    /** Replication */
    UFUNCTION(Category = "ALS|Replication")
    protected void OnRep_RotationMode(EALSRotationMode PrevRotMode) { OnRotationModeChanged(PrevRotMode); }

    UFUNCTION(Category = "ALS|Replication")
    protected void OnRep_ViewMode(EALSViewMode PrevViewMode) { OnViewModeChanged(PrevViewMode); }

    UFUNCTION(Category = "ALS|Replication")
    protected void OnRep_OverlayState(EALSOverlayState PrevOverlayState) { OnOverlayStateChanged(PrevOverlayState); }

    UFUNCTION(Category = "ALS|Replication")
    protected void OnRep_VisibleMesh(const USkeletalMesh PreviousSkeletalMesh) { OnVisibleMeshChanged(PreviousSkeletalMesh); }
}
