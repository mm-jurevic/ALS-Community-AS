class URagdollComponent : UActorComponent {

    const FName NAME_RagdollPose("RagdollPose");
    const FName NAME_root("root");
    const FName NAME_Pelvis("Pelvis");
    const FName NAME_pelvis("pelvis");
    const FName NAME_spine_03("spine_03");

    // -------------------- Properties --------------------

    UPROPERTY(EditDefaultsOnly) FGetUpAnimations GetUpAnimations;

    /** If player hits to the ground with a specified amount of velocity, switch to ragdoll state */
    UPROPERTY(EditDefaultsOnly) bool bRagdollOnLand = true;

    /** If player hits to the ground with an amount of velocity greater than specified value, switch to ragdoll state */
    UPROPERTY(EditDefaultsOnly, meta = (EditCondition = "bRagdollOnLand"))
    float RagdollOnLandVelocity = 1000.0;

    /** If the skeleton uses a reversed pelvis bone, flip the calculation operator */
    UPROPERTY(EditDefaultsOnly)
    protected bool bReversedPelvis = false;

    // -------------------- Variables --------------------

    UPROPERTY(NotVisible, Replicated)
    protected FVector TargetRagdollLocation = FVector::ZeroVector;

    FEvent_Notify RagdollStartEvent;
    FEvent_Notify RagdollEndEvent;

    protected ATempBaseCharacter OwnerCharacter;
    protected UDebugComponent DebugComponent;

    /* Server ragdoll pull force storage*/
    protected float ServerRagdollPull = 0.0f;

    /* Dedicated server mesh default visibility based anim tick option*/
    protected EVisibilityBasedAnimTickOption DefVisBasedTickOp;

    protected bool bPreRagdollURO = false;
    protected bool bRagdollOnGround = false;
    protected bool bRagdollFaceUp = false;
    protected FVector LastRagdollVelocity = FVector::ZeroVector;

    default bReplicates = true;

    // -------------------- Functions --------------------

    void RagdollAction() {
        // Ragdoll Action: Press "Ragdoll Action" to toggle the ragdoll state on or off.
        if (OwnerCharacter.LocomotionSystemComp.GetMovementState() == EALSMovementState::Ragdoll) {
            ReplicatedRagdollEnd();
        } else {
            ReplicatedRagdollStart();
        }
    }

    void ReplicatedRagdollStart() {
        if (OwnerCharacter.HasAuthority()) {
            Multicast_RagdollStart();
        } else {
            Server_RagdollStart();
        }
    }

    void ReplicatedRagdollEnd() {
        if (OwnerCharacter.HasAuthority()) {
            Multicast_RagdollEnd();
        } else {
            Server_RagdollEnd();
        }
    }

    UFUNCTION(BlueprintOverride)
    protected void BeginPlay() {
        OwnerCharacter = Cast<ATempBaseCharacter>(GetOwner());
        DebugComponent = UDebugComponent::Get(GetOwner());
    }

    UFUNCTION(BlueprintOverride)
    void Tick(float DeltaSeconds) {
        if (OwnerCharacter.LocomotionSystemComp.MovementState == EALSMovementState::Ragdoll) {
            RagdollUpdate(DeltaSeconds);
        }
    }

    UFUNCTION(Server)
    private void Server_RagdollStart() { Multicast_RagdollStart(); }

    UFUNCTION(Server)
    private void Server_RagdollEnd() { Multicast_RagdollEnd(); }

    UFUNCTION(NetMulticast)
    private void Multicast_RagdollStart() { RagdollStart(); }

    UFUNCTION(NetMulticast)
    private void Multicast_RagdollEnd() { RagdollEnd(); }

    private void RagdollStart() {
        RagdollStartEvent.Broadcast();

        /** When Networked, disables replicate movement reset TargetRagdollLocation and ServerRagdollPull variable
        and if the host is a dedicated server, change character mesh optimisation option to avoid z-location bug*/
        OwnerCharacter.CharacterMovementComp.bIgnoreClientMovementErrorChecksAndCorrection = true;

        if (System::IsDedicatedServer()) {
            DefVisBasedTickOp = OwnerCharacter.Mesh.VisibilityBasedAnimTickOption;
            OwnerCharacter.Mesh.VisibilityBasedAnimTickOption = EVisibilityBasedAnimTickOption::AlwaysTickPoseAndRefreshBones;
        }
        TargetRagdollLocation = OwnerCharacter.Mesh.GetSocketLocation(NAME_Pelvis);
        ServerRagdollPull = 0;

        // Disable URO
        bPreRagdollURO = OwnerCharacter.Mesh.bEnableUpdateRateOptimizations;
        OwnerCharacter.Mesh.bEnableUpdateRateOptimizations = false;

        // Step 1: Clear the Character Movement Mode and set the Movement State to Ragdoll
        OwnerCharacter.CharacterMovementComp.SetMovementMode(EMovementMode::MOVE_None);
        OwnerCharacter.LocomotionSystemComp.SetMovementState(EALSMovementState::Ragdoll);

        // Step 2: Disable capsule collision and enable mesh physics simulation starting from the pelvis.
        OwnerCharacter.CapsuleComponent.SetCollisionEnabled(ECollisionEnabled::NoCollision);
        OwnerCharacter.Mesh.SetCollisionObjectType(ECollisionChannel::PhysicsBody);
        OwnerCharacter.Mesh.SetCollisionEnabled(ECollisionEnabled::QueryAndPhysics);
        OwnerCharacter.Mesh.SetAllBodiesBelowSimulatePhysics(NAME_Pelvis, true, true);

        // Step 3: Stop any active montages.
        if (OwnerCharacter.Mesh.GetAnimInstance().isValid()) {
            OwnerCharacter.Mesh.GetAnimInstance().Montage_Stop(0.2f);
        }

        // Fixes character mesh is showing default A pose for a split-second just before ragdoll ends in listen server games
        OwnerCharacter.Mesh.SetRagdollAutonomousPoseLock(true);

        OwnerCharacter.SetReplicateMovement(false);
    }

    private void RagdollEnd() {
        /** Re-enable Replicate Movement and if the host is a dedicated server set mesh visibility based anim
            tick option back to default*/

        if (System::IsDedicatedServer()) {
            OwnerCharacter.Mesh.VisibilityBasedAnimTickOption = DefVisBasedTickOp;
        }

        OwnerCharacter.Mesh.bEnableUpdateRateOptimizations = bPreRagdollURO;

        // Revert back to default settings
        OwnerCharacter.CharacterMovementComp.bIgnoreClientMovementErrorChecksAndCorrection = false;
        OwnerCharacter.Mesh.SetRagdollAutonomousPoseLock(false);
        OwnerCharacter.SetReplicateMovement(true);

        // Step 1: Save a snapshot of the current Ragdoll Pose for use in AnimGraph to blend out of the ragdoll
        if (OwnerCharacter.Mesh.GetAnimInstance().isValid()) {
            OwnerCharacter.Mesh.GetAnimInstance().SavePoseSnapshot(NAME_RagdollPose);
        }

        // Step 2: If the ragdoll is on the ground, set the movement mode to walking and play a Get Up animation.
        // If not, set the movement mode to falling and update the character movement velocity to match the last ragdoll velocity.
        if (bRagdollOnGround) {
            OwnerCharacter.CharacterMovementComp.SetMovementMode(EMovementMode::MOVE_Walking);
            if (OwnerCharacter.Mesh.GetAnimInstance().isValid()) {
                OwnerCharacter.Mesh.GetAnimInstance().Montage_Play(GetGetUpAnimation(bRagdollFaceUp), 1.0f, EMontagePlayReturnType::MontageLength, 0.0f, true);
            }
        } else {
            OwnerCharacter.CharacterMovementComp.SetMovementMode(EMovementMode::MOVE_Falling);
            OwnerCharacter.CharacterMovementComp.Velocity = LastRagdollVelocity;
        }

        // Step 3: Re-Enable capsule collision, and disable physics simulation on the OwnerCharacter.Mesh.
        OwnerCharacter.CapsuleComponent.SetCollisionEnabled(ECollisionEnabled::QueryAndPhysics);
        OwnerCharacter.Mesh.SetCollisionObjectType(ECollisionChannel::Pawn);
        OwnerCharacter.Mesh.SetCollisionEnabled(ECollisionEnabled::QueryOnly);
        OwnerCharacter.Mesh.SetAllBodiesSimulatePhysics(false);

        RagdollEndEvent.Broadcast();
    }

    UFUNCTION(Server, Unreliable)
    private void Server_SetMeshLocationDuringRagdoll(FVector MeshLocation) { TargetRagdollLocation = MeshLocation; }

    private void RagdollUpdate(float DeltaTime) {
        OwnerCharacter.Mesh.SetRagdollAutonomousPoseLock(false);

        // Set the Last Ragdoll Velocity.
        const FVector NewRagdollVel = OwnerCharacter.Mesh.GetPhysicsLinearVelocity(NAME_root);
        LastRagdollVelocity = (NewRagdollVel != FVector::ZeroVector || OwnerCharacter.IsLocallyControlled()) ? NewRagdollVel : LastRagdollVelocity / 2;

        // Use the Ragdoll Velocity to scale the ragdoll's joint strength for physical animation.
        const float SpringValue = Math::GetMappedRangeValueClamped(FVector2D(0.0f, 1000.0), FVector2D(0.0f, 25000.0), LastRagdollVelocity.Size());
        OwnerCharacter.Mesh.SetAllMotorsAngularDriveParams(SpringValue, 0.0f, 0.0f, false);

        // Disable Gravity if falling faster than -4000 to prevent continual acceleration.
        // This also prevents the ragdoll from going through the floor.
        const bool bEnableGrav = LastRagdollVelocity.Z > -4000.0f;
        OwnerCharacter.Mesh.SetEnableGravity(bEnableGrav);

        // Update the Actor location to follow the ragdoll.
        SetActorLocationDuringRagdoll(DeltaTime);
    }

    private void SetActorLocationDuringRagdoll(float DeltaTime) {
        if (OwnerCharacter.IsLocallyControlled()) {
            // Set the pelvis as the target location.
            TargetRagdollLocation = OwnerCharacter.Mesh.GetSocketLocation(NAME_Pelvis);
            if (!OwnerCharacter.HasAuthority()) {
                Server_SetMeshLocationDuringRagdoll(TargetRagdollLocation);
            }
        }

        // Determine whether the ragdoll is facing up or down and set the target rotation accordingly.
        const FRotator PelvisRot = OwnerCharacter.Mesh.GetSocketRotation(NAME_Pelvis);

        if (bReversedPelvis) {
            bRagdollFaceUp = PelvisRot.Roll > 0.0f;
        } else {
            bRagdollFaceUp = PelvisRot.Roll < 0.0f;
        }

        const FRotator TargetRagdollRotation(0.0f, bRagdollFaceUp ? PelvisRot.Yaw - 180.0f : PelvisRot.Yaw, 0.0f);

        // Trace downward from the target location to offset the target location,
        // preventing the lower half of the capsule from going through the floor when the ragdoll is laying on the ground.
        const FVector TraceVect(TargetRagdollLocation.X, TargetRagdollLocation.Y, TargetRagdollLocation.Z - OwnerCharacter.CapsuleComponent.GetScaledCapsuleHalfHeight());

        FCollisionQueryParams Params;
        Params.AddIgnoredActor(OwnerCharacter);

        FHitResult HitResult;
        const bool bHit = System::LineTraceSingleByChannel(HitResult, TargetRagdollLocation, TraceVect, ECollisionChannel::ECC_Visibility, Params);

        if (DebugComponent.isValid() && DebugComponent.bShowTraces) {
            DebugUtils::DrawDebugLineTraceSingle(TargetRagdollLocation, TraceVect, EDrawDebugTrace::ForOneFrame, bHit, HitResult, FLinearColor::Red, FLinearColor::Green, 1.0f);
        }

        bRagdollOnGround = HitResult.isValidBlockingHit();
        FVector NewRagdollLoc = TargetRagdollLocation;

        if (bRagdollOnGround) {
            const float ImpactDistZ = Math::Abs(HitResult.ImpactPoint.Z - HitResult.TraceStart.Z);
            NewRagdollLoc.Z += OwnerCharacter.CapsuleComponent.GetScaledCapsuleHalfHeight() - ImpactDistZ + 2.0f;
        }

        if (!OwnerCharacter.IsLocallyControlled()) {
            ServerRagdollPull = Math::FInterpTo(ServerRagdollPull, 750.0f, DeltaTime, 0.6f);
            float RagdollSpeed = FVector(LastRagdollVelocity.X, LastRagdollVelocity.Y, 0).Size();
            FName RagdollSocketPullName = RagdollSpeed > 300 ? NAME_spine_03 : NAME_pelvis;
            OwnerCharacter.Mesh.AddForce((TargetRagdollLocation - OwnerCharacter.Mesh.GetSocketLocation(RagdollSocketPullName)) * ServerRagdollPull, RagdollSocketPullName, true);
        }

        OwnerCharacter.LocomotionSystemComp.SetActorLocationAndTargetRotation(bRagdollOnGround ? NewRagdollLoc : TargetRagdollLocation, TargetRagdollRotation);
    }

    // TODO: remove overlay state dep from here
    private UAnimMontage GetGetUpAnimation(bool bRagdollFaceUpState) {
        switch (OwnerCharacter.LocomotionSystemComp.GetOverlayState()) {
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
}
