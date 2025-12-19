UCLASS(Abstract)
class UALSMantleComponentAS : UActorComponent {

    // -------------------- Properties --------------------

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Mantle System")
    protected FALSMantleTraceSettingsAS GroundedTraceSettings;

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Mantle System")
    protected FALSMantleTraceSettingsAS AutomaticTraceSettings;

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Mantle System")
    protected FALSMantleTraceSettingsAS FallingTraceSettings;

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Mantle System")
    protected UCurveFloat MantleTimelineCurve;

    /** Profile to use to detect objects we allow mantling */
    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Mantle System")
    protected FName MantleObjectDetectionProfile = n"IgnoreOnlyPawn";

    // TODO
    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Mantle System")
    protected ECollisionChannel WalkableSurfaceDetectionChannel = ECollisionChannel::ECC_Visibility;

    /** If a dynamic object has a velocity bigger than this value, do not start mantle */
    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Mantle System")
    protected float AcceptableVelocityWhileMantling = 10.0;

    // -------------------- Variables --------------------

    UPROPERTY(NotVisible, BlueprintReadOnly, Category = "ALS|Mantle System")
    protected FALSMantleParamsAS MantleParams;

    UPROPERTY(NotVisible, BlueprintReadOnly, Category = "ALS|Mantle System")
    protected FALSComponentAndTransformAS MantleLedgeLS;

    UPROPERTY(NotVisible, BlueprintReadOnly, Category = "ALS|Mantle System")
    protected FTransform MantleTarget = FTransform::Identity;

    UPROPERTY(NotVisible, BlueprintReadOnly, Category = "ALS|Mantle System")
    protected FTransform MantleActualStartOffset = FTransform::Identity;

    UPROPERTY(NotVisible, BlueprintReadOnly, Category = "ALS|Mantle System")
    protected FTransform MantleAnimatedStartOffset = FTransform::Identity;

    UPROPERTY(NotVisible)
    private AALSBaseCharacter OwnerCharacter;

    UPROPERTY(NotVisible)
    private UALSDebugComponent ALSDebugComponent = nullptr;

    UPROPERTY(NotVisible)
    private UTimelineComponent MantleTimeline = nullptr;

    // -------------------- Defaults --------------------

    default GroundedTraceSettings.MaxLedgeHeight = 250;
    default GroundedTraceSettings.MinLedgeHeight = 50;
    default GroundedTraceSettings.ReachDistance = 75;
    default GroundedTraceSettings.ForwardTraceRadius = 30;
    default GroundedTraceSettings.DownwardTraceRadius = 30;

    default AutomaticTraceSettings.MaxLedgeHeight = 80;
    default AutomaticTraceSettings.MinLedgeHeight = 40;
    default AutomaticTraceSettings.ReachDistance = 50;
    default AutomaticTraceSettings.ForwardTraceRadius = 30;
    default AutomaticTraceSettings.DownwardTraceRadius = 30;

    default FallingTraceSettings.MaxLedgeHeight = 150;
    default FallingTraceSettings.MinLedgeHeight = 50;
    default FallingTraceSettings.ReachDistance = 70;
    default FallingTraceSettings.ForwardTraceRadius = 30;
    default FallingTraceSettings.DownwardTraceRadius = 30;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    protected void BeginPlay() {
        if (GetOwner().isNotValid())
            return;

        OwnerCharacter = Cast<AALSBaseCharacter>(GetOwner());

        if (OwnerCharacter.isNotValid())
            return;


        MantleTimeline = UTimelineComponent::Create(GetOwner(), n"MantleTimeline");
        ALSDebugComponent = UALSDebugComponent::Get(OwnerCharacter);

        AddTickPrerequisiteActor(OwnerCharacter); // Always tick after owner, so we'll use updated values

        // Bindings
        FOnTimelineFloat TimelineUpdated;
        FOnTimelineEvent TimelineFinished;
        TimelineUpdated.BindUFunction(this, n"MantleUpdate");
        TimelineFinished.BindUFunction(this, n"MantleEnd");
        MantleTimeline.SetTimelineFinishedFunc(TimelineFinished);
        MantleTimeline.SetLooping(false);
        MantleTimeline.SetTimelineLengthMode(ETimelineLengthMode::TL_TimelineLength);
        MantleTimeline.AddInterpFloat(MantleTimelineCurve, TimelineUpdated);

        OwnerCharacter.JumpPressedDelegate.AddUFunction(this, n"OnOwnerJumpInput");
        OwnerCharacter.RagdollStateChangedDelegate.AddUFunction(this, n"OnOwnerRagdollStateChanged");
    }

    UFUNCTION(BlueprintOverride)
    protected void Tick(float deltaSeconds) {
        if (OwnerCharacter.isValid() && OwnerCharacter.GetMovementState() == EALSMovementState::InAir) {
            // Perform a mantle check if falling while movement input is pressed.
            if (OwnerCharacter.HasMovementInput()) {
                MantleCheck(FallingTraceSettings, EDrawDebugTrace::ForOneFrame);
            }
        }
    }

    UFUNCTION()
    private void OnOwnerJumpInput() {
        // Check if character is able to do one of the special mantling
        if (OwnerCharacter.isValid() && OwnerCharacter.MovementAction == EALSMovementAction::None) {

            if (OwnerCharacter.MovementState == EALSMovementState::Grounded) {

                if (OwnerCharacter.bHasMovementInput) {
                    MantleCheck(GroundedTraceSettings, EDrawDebugTrace::ForDuration);
                }

            } else if (OwnerCharacter.MovementState == EALSMovementState::InAir) {
                MantleCheck(FallingTraceSettings, EDrawDebugTrace::ForDuration);
            }
        }
    }

    UFUNCTION()
    private void OnOwnerRagdollStateChanged(bool bRagdollState) {
        // If owner is going into ragdoll state, stop mantling immediately
        if (bRagdollState) {
            MantleTimeline.Stop();
        }
    }

    // TODO: MantleAssetResolver
    /** Implement on BP to get correct mantle parameter set according to character state */
    UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Mantle System")
    FALSMantleAssetAS GetMantleAsset(EALSMantleType mantleType, EALSOverlayState currentOverlayState) {
        return FALSMantleAssetAS();
    }

    /** Mantling*/
    UFUNCTION(Server)
    protected void Server_MantleStart(float MantleHeight, FALSComponentAndTransformAS MantleLedgeWS, EALSMantleType MantleType) {
        Multicast_MantleStart(MantleHeight, MantleLedgeWS, MantleType);
    }

    UFUNCTION(NetMulticast)
    protected void Multicast_MantleStart(float MantleHeight, FALSComponentAndTransformAS MantleLedgeWS, EALSMantleType MantleType) {
        if (OwnerCharacter.isValid() && !OwnerCharacter.IsLocallyControlled()) {
            MantleStart(MantleHeight, MantleLedgeWS, MantleType);
        }
    }

    UFUNCTION()
    private bool MantleCheck(const FALSMantleTraceSettingsAS traceSettings, EDrawDebugTrace debugType) {
        if (OwnerCharacter.isNotValid())
            return false;

        // Step 1: Trace forward to find a wall / object the character cannot walk on.
        const FVector TraceDirection = OwnerCharacter.ActorForwardVector;
        const FVector CapsuleBaseLocation = ALSMath::GetCapsuleBaseLocationAS(2.0f, OwnerCharacter.CapsuleComponent);
        FVector TraceStart = CapsuleBaseLocation + TraceDirection * -30.0f;
        TraceStart.Z += (traceSettings.MaxLedgeHeight + traceSettings.MinLedgeHeight) / 2.0f;
        const FVector TraceEnd = TraceStart + TraceDirection * traceSettings.ReachDistance;
        const float HalfHeight = 1.0f + (traceSettings.MaxLedgeHeight - traceSettings.MinLedgeHeight) / 2.0f;

        check(World.isValid(), "World invalid");

        // FCollisionQueryParams Params;
        // Params.AddIgnoredActor(OwnerCharacter);

        TArray<AActor> actorsToIgnore;
        actorsToIgnore.Add(OwnerCharacter);

        FHitResult HitResult;
        {
            // const FCollisionShape CapsuleCollisionShape = FCollisionShape::MakeCapsule(traceSettings.ForwardTraceRadius, HalfHeight);
            // const bool bHit = World.SweepSingleByProfile(HitResult, TraceStart, TraceEnd, FQuat::Identity, MantleObjectDetectionProfile, CapsuleCollisionShape, Params);
            const bool bHit = System::CapsuleTraceSingleByProfile(TraceStart,
                                                                  TraceEnd,
                                                                  traceSettings.ForwardTraceRadius,
                                                                  HalfHeight,
                                                                  MantleObjectDetectionProfile,
                                                                  false,
                                                                  actorsToIgnore,
                                                                  EDrawDebugTrace::None,
                                                                  HitResult,
                                                                  true);

            // TODO
            /* if (ALSDebugComponent.isValid() && ALSDebugComponent.GetShowTraces()) {
                UALSDebugComponent::DrawDebugCapsuleTraceSingle(World, TraceStart, TraceEnd, CapsuleCollisionShape, debugType, bHit, HitResult, FLinearColor::Black, FLinearColor::Black, 1.0f);
            } */
        }

        if (!HitResult.isValidBlockingHit() || OwnerCharacter.CharacterMovement.IsWalkable(HitResult)) {
            // Not a valid surface to mantle
            return false;
        }

        if (HitResult.GetComponent() != nullptr) {
            UPrimitiveComponent PrimitiveComponent = HitResult.GetComponent();
            if (PrimitiveComponent.isValid() && PrimitiveComponent.GetComponentVelocity().Size() > AcceptableVelocityWhileMantling) {
                // The surface to mantle moves too fast
                return false;
            }
        }

        const FVector InitialTraceImpactPoint = HitResult.ImpactPoint;
        const FVector InitialTraceNormal = HitResult.ImpactNormal;

        // Step 2: Trace downward from the first trace's Impact Point and determine if the hit location is walkable.
        FVector DownwardTraceEnd = InitialTraceImpactPoint;
        DownwardTraceEnd.Z = CapsuleBaseLocation.Z;
        DownwardTraceEnd += InitialTraceNormal * -15.0f;
        FVector DownwardTraceStart = DownwardTraceEnd;
        DownwardTraceStart.Z += traceSettings.MaxLedgeHeight + traceSettings.DownwardTraceRadius + 1.0f;

        {
            // const FCollisionShape SphereCollisionShape = FCollisionShape::MakeSphere(traceSettings.DownwardTraceRadius);
            // const bool bHit = World.SweepSingleByChannel(HitResult, DownwardTraceStart, DownwardTraceEnd, FQuat::Identity, WalkableSurfaceDetectionChannel, SphereCollisionShape, Params);
            const bool bHit = System::SphereTraceSingle(DownwardTraceStart,
                                                        DownwardTraceEnd,
                                                        traceSettings.DownwardTraceRadius,
                                                        ETraceTypeQuery::Visibility,
                                                        false,
                                                        actorsToIgnore,
                                                        EDrawDebugTrace::None,
                                                        HitResult,
                                                        true);

            // TODO
            /* if (ALSDebugComponent.isValid() && ALSDebugComponent.GetShowTraces()) {
                UALSDebugComponent::DrawDebugSphereTraceSingle(World, TraceStart, TraceEnd, SphereCollisionShape, debugType, bHit, HitResult, FLinearColor::Black, FLinearColor::Black, 1.0f);
            } */
        }

        if (!OwnerCharacter.CharacterMovement.IsWalkable(HitResult)) {
            // Not a valid surface to mantle
            return false;
        }

        const FVector DownTraceLocation(HitResult.Location.X, HitResult.Location.Y, HitResult.ImpactPoint.Z);
        UPrimitiveComponent HitComponent = HitResult.GetComponent();

        // Step 3: Check if the capsule has room to stand at the downward trace's location.
        // If so, set that location as the Target Transform and calculate the mantle height.
        const FVector CapsuleLocationFBase = ALSMath::GetCapsuleLocationFromBaseAS(DownTraceLocation, 2.0f, OwnerCharacter.CapsuleComponent);
        const bool bCapsuleHasRoom =
            ALSMath::CapsuleHasRoomCheckAS(OwnerCharacter.CapsuleComponent, CapsuleLocationFBase, 0.0f, 0.0f, debugType, ALSDebugComponent.isValid() && ALSDebugComponent.GetShowTraces());

        if (!bCapsuleHasRoom) {
            // Capsule doesn't have enough room to mantle
            return false;
        }

        const FTransform TargetTransform((InitialTraceNormal * FVector(-1.0f, -1.0f, 0.0f)).ToOrientationRotator(), CapsuleLocationFBase, FVector::OneVector);

        const float MantleHeight = (CapsuleLocationFBase - OwnerCharacter.GetActorLocation()).Z;

        // Step 4: Determine the Mantle Type by checking the movement mode and Mantle Height.
        EALSMantleType MantleType;
        if (OwnerCharacter.GetMovementState() == EALSMovementState::InAir) {
            MantleType = EALSMantleType::FallingCatch;
        } else {
            MantleType = MantleHeight > 125.0f ? EALSMantleType::HighMantle : EALSMantleType::LowMantle;
        }

        // Step 5: If everything checks out, start the Mantle
        FALSComponentAndTransformAS MantleWS;
        MantleWS.Component = HitComponent;
        MantleWS.Transform = TargetTransform;
        MantleStart(MantleHeight, MantleWS, MantleType);
        Server_MantleStart(MantleHeight, MantleWS, MantleType);

        return true;
    }

    UFUNCTION()
    private void MantleStart(float mantleHeight, const FALSComponentAndTransformAS mantleLedgeWS, EALSMantleType mantleType) {
        Print("MantleStart0: ", Color = FLinearColor::Green);
        if (OwnerCharacter == nullptr || mantleLedgeWS.Component.isNotValid() || MantleTimeline.isNotValid())
            return;

        if (mantleType != EALSMantleType::LowMantle && OwnerCharacter.IsA(AALSCharacter)) {
            Cast<AALSCharacter>(OwnerCharacter).ClearHeldObject();
        }

        // Disable ticking during mantle
        SetComponentTickEnabled(false);

        // Step 1: Get the Mantle Asset and use it to set the new Mantle Params.
        const FALSMantleAssetAS mantleAsset = GetMantleAsset(mantleType, OwnerCharacter.GetOverlayState());
        check(mantleAsset.PositionCorrectionCurve.isValid());

        MantleParams.AnimMontage = mantleAsset.AnimMontage;
        MantleParams.PositionCorrectionCurve = mantleAsset.PositionCorrectionCurve;
        MantleParams.StartingOffset = mantleAsset.StartingOffset;
        MantleParams.StartingPosition =
            Math::GetMappedRangeValueClamped(FVector2D(mantleAsset.LowHeight, mantleAsset.HighHeight), FVector2D(mantleAsset.LowStartPosition, mantleAsset.HighStartPosition), mantleHeight);
        MantleParams.PlayRate = Math::GetMappedRangeValueClamped(FVector2D(mantleAsset.LowHeight, mantleAsset.HighHeight), FVector2D(mantleAsset.LowPlayRate, mantleAsset.HighPlayRate), mantleHeight);

        // Step 2: Convert the world space target to the mantle component's local space for use in moving objects.
        MantleLedgeLS.Component = mantleLedgeWS.Component;
        MantleLedgeLS.Transform = mantleLedgeWS.Transform * mantleLedgeWS.Component.WorldTransform.Inverse();

        // Step 3: Set the Mantle Target and calculate the Starting Offset
        // (offset amount between the actor and target transform).
        MantleTarget = mantleLedgeWS.Transform;
        MantleActualStartOffset = ALSMath::TransformSubAS(OwnerCharacter.GetActorTransform(), MantleTarget);

        // Step 4: Calculate the Animated Start Offset from the Target Location.
        // This would be the location the actual animation starts at relative to the Target Transform.
        FVector rotatedVector = MantleTarget.GetRotation().Vector() * MantleParams.StartingOffset.Y;
        rotatedVector.Z = MantleParams.StartingOffset.Z;
        const FTransform startOffset(MantleTarget.Rotator(), MantleTarget.GetLocation() - rotatedVector, FVector::OneVector);
        MantleAnimatedStartOffset = ALSMath::TransformSubAS(startOffset, MantleTarget);

        // Step 5: Clear the Character Movement Mode and set the Movement State to Mantling
        OwnerCharacter.CharacterMovement.SetMovementMode(EMovementMode::MOVE_None);
        OwnerCharacter.SetMovementState(EALSMovementState::Mantling);

        // Step 6: Configure the Mantle Timeline so that it is the same length as the
        // Lerp/Correction curve minus the starting position, and plays at the same speed as the animation.
        // Then start the timeline.
        float32 minTime = 0.0;
        float32 maxTime = 0.0;
        MantleParams.PositionCorrectionCurve.GetTimeRange(minTime, maxTime);
        MantleTimeline.SetTimelineLength(maxTime - MantleParams.StartingPosition);
        MantleTimeline.SetPlayRate(MantleParams.PlayRate);
        MantleTimeline.PlayFromStart();

        // Step 7: Play the Anim Montage if valid.
        if (MantleParams.AnimMontage.isValid() && OwnerCharacter.Mesh.GetAnimInstance().isValid()) {
            OwnerCharacter.Mesh.GetAnimInstance().Montage_Play(MantleParams.AnimMontage, MantleParams.PlayRate, EMontagePlayReturnType::MontageLength, MantleParams.StartingPosition, false);
        }
    }

    UFUNCTION()
    private void MantleUpdate(float32 blendIn) {
        Print(f"MantleUpdate0: {blendIn=}", Color = FLinearColor::Yellow);
        if (OwnerCharacter.isNotValid())
            return;

        // Step 1: Continually update the mantle target from the stored local transform to follow along with moving objects
        MantleTarget = ALSMath::MantleComponentLocalToWorld(MantleLedgeLS);

        // Step 2: Update the Position and Correction Alphas using the Position/Correction curve set for each Mantle.
        const FVector CurveVec = MantleParams.PositionCorrectionCurve.GetVectorValue(MantleParams.StartingPosition + MantleTimeline.PlaybackPosition);
        const float PositionAlpha = CurveVec.X;
        const float XYCorrectionAlpha = CurveVec.Y;
        const float ZCorrectionAlpha = CurveVec.Z;

        // Step 3: Lerp multiple transforms together for independent control over the horizontal
        // and vertical blend to the animated start position, as well as the target position.

        // Blend into the animated horizontal and rotation offset using the Y value of the Position/Correction Curve.
        const FTransform TargetHzTransform(MantleAnimatedStartOffset.GetRotation(),
                                           FVector(MantleAnimatedStartOffset.GetLocation().X, MantleAnimatedStartOffset.GetLocation().Y, MantleActualStartOffset.GetLocation().Z),
                                           FVector::OneVector);

        const FTransform HzLerpResult = KismetMath::TLerp(MantleActualStartOffset, TargetHzTransform, XYCorrectionAlpha);

        // Blend into the animated vertical offset using the Z value of the Position/Correction Curve.
        const FTransform TargetVtTransform(MantleActualStartOffset.GetRotation(),
                                           FVector(MantleActualStartOffset.GetLocation().X, MantleActualStartOffset.GetLocation().Y, MantleAnimatedStartOffset.GetLocation().Z),
                                           FVector::OneVector);

        const FTransform VtLerpResult = KismetMath::TLerp(MantleActualStartOffset, TargetVtTransform, ZCorrectionAlpha);

        const FTransform ResultTransform(HzLerpResult.GetRotation(), FVector(HzLerpResult.GetLocation().X, HzLerpResult.GetLocation().Y, VtLerpResult.GetLocation().Z), FVector::OneVector);

        // Blend from the currently blending transforms into the final mantle target using the X
        // value of the Position/Correction Curve.
        const FTransform ResultLerp = KismetMath::TLerp(ALSMath::TransformAddAS(MantleTarget, ResultTransform), MantleTarget, PositionAlpha);

        // Initial Blend In (controlled in the timeline curve) to allow the actor to blend into the Position/Correction
        // curve at the midpoint. This prevents pops when mantling an object lower than the animated mantle.
        const FTransform LerpedTarget = KismetMath::TLerp(ALSMath::TransformAddAS(MantleTarget, MantleActualStartOffset), ResultLerp, blendIn);

        Print("MantleUpdate1: ", Color = FLinearColor::Yellow);

        // Step 4: Set the actors location and rotation to the Lerped Target.
        OwnerCharacter.SetActorLocationAndTargetRotation(LerpedTarget.GetLocation(), LerpedTarget.GetRotation().Rotator());
    }

    UFUNCTION()
    private void MantleEnd() {
        Print("MantleEnd: ", Color = FLinearColor::Red);
        if (OwnerCharacter.isNotValid())
            return;

        // Set the Character Movement Mode to Walking
        OwnerCharacter.CharacterMovement.SetMovementMode(EMovementMode::MOVE_Walking);

        if (OwnerCharacter.IsA(AALSCharacter)) {
            Cast<AALSCharacter>(OwnerCharacter).UpdateHeldObject();
        }

        // Enable ticking back after mantle ends
        SetComponentTickEnabled(true);
    }
}
