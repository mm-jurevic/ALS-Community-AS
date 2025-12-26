/**
 * Main anim instance class for character
 */
 UCLASS(Abstract)
class UALSCharacterAnim : UAnimInstance {

    const FName NAME_BasePose_CLF("BasePose_CLF");
    const FName NAME_BasePose_N("BasePose_N");
    const FName NAME_Enable_FootIK_R("Enable_FootIK_R");
    const FName NAME_Enable_FootIK_L("Enable_FootIK_L");
    const FName NAME_Enable_HandIK_L("Enable_HandIK_L");
    const FName NAME_Enable_HandIK_R("Enable_HandIK_R");
    const FName NAME_Enable_Transition("Enable_Transition");
    const FName NAME_FootLock_L("FootLock_L");
    const FName NAME_FootLock_R("FootLock_R");
    const FName NAME_Grounded___Slot("Grounded Slot");
    const FName NAME_Layering_Arm_L("Layering_Arm_L");
    const FName NAME_Layering_Arm_L_Add("Layering_Arm_L_Add");
    const FName NAME_Layering_Arm_L_LS("Layering_Arm_L_LS");
    const FName NAME_Layering_Arm_R("Layering_Arm_R");
    const FName NAME_Layering_Arm_R_Add("Layering_Arm_R_Add");
    const FName NAME_Layering_Arm_R_LS("Layering_Arm_R_LS");
    const FName NAME_Layering_Hand_L("Layering_Hand_L");
    const FName NAME_Layering_Hand_R("Layering_Hand_R");
    const FName NAME_Layering_Head_Add("Layering_Head_Add");
    const FName NAME_Layering_Spine_Add("Layering_Spine_Add");
    const FName NAME_Mask_AimOffset("Mask_AimOffset");
    const FName NAME_Mask_LandPrediction("Mask_LandPrediction");
    const FName NAME__ALSCharacterAnimInstance__RotationAmount("RotationAmount");
    const FName NAME_VB___foot_target_l("VB foot_target_l");
    const FName NAME_VB___foot_target_r("VB foot_target_r");
    const FName NAME_W_Gait("W_Gait");
    const FName NAME__ALSCharacterAnimInstance__root("root");
    const FName NAME__TransitionSlot_N_TurnRotate("(N) Turn/Rotate");
    const FName NAME__TransitionSlot_CLF_TurnRotate("(CLF) Turn/Rotate");

    // ---------------- Properties ------------------------

    /** References */
    UPROPERTY(BlueprintReadOnly, Category = "Read Only Data|Character Information")
    AALSBaseCharacter Character = nullptr;

    /** Character Information */
    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Character Information", Meta = (ShowOnlyInnerProperties))
    FALSAnimCharacterInformation CharacterInformation;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSMovementState MovementState = EALSMovementState::None;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSMovementAction MovementAction = EALSMovementAction::None;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSRotationMode RotationMode = EALSRotationMode::VelocityDirection;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSGait Gait = EALSGait::Walking;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSStance Stance = EALSStance::Standing;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSOverlayState OverlayState = EALSOverlayState::Default;

    /** Anim Graph - Grounded */
    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Grounded", Meta = (ShowOnlyInnerProperties))
    FALSAnimGraphGrounded Grounded;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Grounded")
    FALSVelocityBlend VelocityBlend;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Grounded")
    FALSLeanAmount LeanAmount;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Grounded")
    FVector RelativeAccelerationAmount = FVector::ZeroVector;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Grounded")
    EALSGroundedEntryState GroundedEntryState = EALSGroundedEntryState::None;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Grounded")
    EALSMovementDirection MovementDirection = EALSMovementDirection::Forward;

    /** Anim Graph - In Air */
    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - In Air", Meta = (ShowOnlyInnerProperties))
    FALSAnimGraphInAir InAir;

    /** Anim Graph - Aiming Values */
    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Aiming Values", Meta = (ShowOnlyInnerProperties))
    FALSAnimGraphAimingValues AimingValues;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Aiming Values")
    FVector2D SmoothedAimingAngle = FVector2D::ZeroVector;

    /** Anim Graph - Ragdoll */
    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Ragdoll")
    float FlailRate = 0.0;

    /** Anim Graph - Layer Blending */
    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Layer Blending", Meta = (ShowOnlyInnerProperties))
    FALSAnimGraphLayerBlending LayerBlendingValues;

    /** Anim Graph - Foot IK */
    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "Read Only Data|Anim Graph - Foot IK", Meta = (ShowOnlyInnerProperties))
    FALSAnimGraphFootIK FootIKValues;

    /** Turn In Place */
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Turn In Place", Meta = (ShowOnlyInnerProperties))
    FALSAnimTurnInPlace TurnInPlaceValues;

    /** Rotate In Place */
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Rotate In Place", Meta = (ShowOnlyInnerProperties))
    FALSAnimRotateInPlace RotateInPlace;

    /** Configuration */
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Main Configuration", Meta = (ShowOnlyInnerProperties))
    FALSAnimConfiguration Config;

    /** Blend Curves */

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Blend Curves")
    UCurveFloat DiagonalScaleAmountCurve = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Blend Curves")
    UCurveFloat StrideBlend_N_Walk = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Blend Curves")
    UCurveFloat StrideBlend_N_Run = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Blend Curves")
    UCurveFloat StrideBlend_C_Walk = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Blend Curves")
    UCurveFloat LandPredictionCurve = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Blend Curves")
    UCurveFloat LeanInAirCurve = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Blend Curves")
    UCurveVector YawOffset_FB = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Blend Curves")
    UCurveVector YawOffset_LR = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Dynamic Transition")
    UAnimSequenceBase TransitionAnim_R = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Dynamic Transition")
    UAnimSequenceBase TransitionAnim_L = nullptr;

    /** IK Bone Names */
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Anim Graph - Foot IK")
    FName IkFootL_BoneName = n"ik_foot_l";

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Configuration|Anim Graph - Foot IK")
    FName IkFootR_BoneName = n"ik_foot_r";

    /** Transition animations */

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase NStopR;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase NStopL;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase CLF_Stop;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase N_QuickStop;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Roll_To_Idle;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Land_To_Idle;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Bow_Relaxed_To_Ready;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Bow_Ready_To_Relaxed;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase M4A1_Relaxed_To_Ready;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase M4A1_Ready_To_Relaxed;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Pistol_1H_Relaxed_To_Ready;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Pistol_1H_Ready_To_Relaxed;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Pistol_2H_Relaxed_To_Ready;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Pistol_2H_Ready_To_Relaxed;

    // ---------------- Variables -------------------------

    private FTimerHandle OnPivotTimer;
    private FTimerHandle PlayDynamicTransitionTimer;
    private FTimerHandle OnJumpedTimer;

    private bool bCanPlayDynamicTransition = true;

    private UDebugComponent ALSDebugComponent;

    // ---------------- Functions -------------------------

    UFUNCTION(BlueprintOverride)
    void BlueprintInitializeAnimation() {
        // TODO: use basic ACharacter
        Character = Cast<AALSBaseCharacter>(TryGetPawnOwner());
        if (Character.isValid()) {
            Character.OnJumpedDelegate.AddUFunction(this, n"OnJumped");
        }
    }

    UFUNCTION(BlueprintOverride)
    void BlueprintBeginPlay() {
        // it seems to be that the player pawn components are not really initialized
        // when the call to NativeInitializeAnimation() happens.
        // This is the reason why it is tried here to get the ALS debug component.
        APawn Owner = TryGetPawnOwner();
        if (Owner.isValid()) {
            ALSDebugComponent = UDebugComponent::Get(Owner);
        }
    }

    UFUNCTION(BlueprintOverride)
    void BlueprintUpdateAnimation(float DeltaTimeSeconds) {
        if (Character.isNotValid() || DeltaTimeSeconds == 0.0)
            return;

        // Update rest of character information. Others are reflected into anim bp when they're set inside character class
        CharacterInformation.MovementInputAmount = Character.GetMovementInputAmount();
        CharacterInformation.bHasMovementInput = Character.HasMovementInput();
        CharacterInformation.bIsMoving = Character.IsMoving();
        CharacterInformation.Acceleration = Character.GetAcceleration();
        CharacterInformation.AimYawRate = Character.GetAimYawRate();
        CharacterInformation.Speed = Character.GetSpeed();
        CharacterInformation.Velocity = Character.CharacterMovement.Velocity;
        CharacterInformation.MovementInput = Character.GetMovementInput();
        CharacterInformation.AimingRotation = Character.GetAimingRotation();
        CharacterInformation.CharacterActorRotation = Character.GetActorRotation();
        CharacterInformation.ViewMode = Character.GetViewMode();
        CharacterInformation.PrevMovementState = Character.GetPrevMovementState();
        LayerBlendingValues.OverlayOverrideState = Character.GetOverlayOverrideState();
        MovementState = Character.GetMovementState();
        MovementAction = Character.GetMovementAction();
        Stance = Character.GetStance();
        RotationMode = Character.GetRotationMode();
        Gait = Character.GetGait();
        OverlayState = Character.GetOverlayState();
        GroundedEntryState = Character.GetGroundedEntryState();

        UpdateAimingValues(DeltaTimeSeconds);
        UpdateLayerValues();
        UpdateFootIK(DeltaTimeSeconds);

        if (MovementState == EALSMovementState::Grounded) {
            // Check If Moving Or Not & Enable Movement Animations if IsMoving and HasMovementInput, or if the Speed is greater than 150.
            const bool bPrevShouldMove = Grounded.bShouldMove;
            Grounded.bShouldMove = ShouldMoveCheck();

            if (bPrevShouldMove == false && Grounded.bShouldMove) {
                // Do When Starting To Move
                TurnInPlaceValues.ElapsedDelayTime = 0.0f;
                Grounded.bRotateL = false;
                Grounded.bRotateR = false;
            }

            if (Grounded.bShouldMove) {
                // Do While Moving
                UpdateMovementValues(DeltaTimeSeconds);
                UpdateRotationValues();

            } else {
                // Do While Not Moving
                if (CanRotateInPlace()) {
                    RotateInPlaceCheck();
                } else {
                    Grounded.bRotateL = false;
                    Grounded.bRotateR = false;
                }

                if (CanTurnInPlace()) {
                    TurnInPlaceCheck(DeltaTimeSeconds);
                } else {
                    TurnInPlaceValues.ElapsedDelayTime = 0.0;
                }

                if (CanDynamicTransition()) {
                    DynamicTransitionCheck();
                }
            }
        } else if (MovementState == EALSMovementState::InAir) {
            // Do While InAir
            UpdateInAirValues(DeltaTimeSeconds);

        } else if (MovementState == EALSMovementState::Ragdoll) {
            // Do While Ragdolling
            UpdateRagdollValues();
        }
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Animation")
    void PlayTransition(FALSDynamicMontageParams Parameters) {
        PlaySlotAnimationAsDynamicMontage(Parameters.Animation, NAME_Grounded___Slot, Parameters.BlendInTime, Parameters.BlendOutTime, Parameters.PlayRate, 1, 0.0f, Parameters.StartTime);
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Animation")
    void PlayTransitionChecked(FALSDynamicMontageParams Parameters) {
        if (Stance == EALSStance::Standing && !Grounded.bShouldMove) {
            PlayTransition(Parameters);
        }
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Animation")
    void PlayDynamicTransition(float ReTriggerDelay, FALSDynamicMontageParams Parameters) {
        if (bCanPlayDynamicTransition) {
            bCanPlayDynamicTransition = false;

            // Play Dynamic Additive Transition Animation
            PlayTransition(Parameters);

            PlayDynamicTransitionTimer = System::SetTimer(this, n"PlayDynamicTransitionDelay", ReTriggerDelay, false);
        }
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Event")
    void OnJumped() {
        InAir.bJumped = true;
        InAir.JumpPlayRate = Math::GetMappedRangeValueClamped(FVector2D(0.0f, 600.0), FVector2D(1.2f, 1.5), CharacterInformation.Speed);

        OnJumpedTimer = System::SetTimer(this, n"OnJumpedDelay", 0.1f, false);
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Event")
    void OnPivot() {
        Grounded.bPivot = CharacterInformation.Speed < Config.TriggerPivotSpeedLimit;
        OnPivotTimer = System::SetTimer(this, n"OnPivotDelay", 0.1f, false);
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Grounded")
    protected void SetTrackedHipsDirection(EALSHipsDirection HipsDirection) { Grounded.TrackedHipsDirection = HipsDirection; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Grounded")
    protected void SetGroundedEntryState(EALSGroundedEntryState NewState) { GroundedEntryState = NewState; }

    /** Enable Movement Animations if IsMoving and HasMovementInput, or if the Speed is greater than 150. */
    UFUNCTION(BlueprintCallable, Category = "ALS|Grounded")
    protected bool ShouldMoveCheck() const { return (CharacterInformation.bIsMoving && CharacterInformation.bHasMovementInput) || CharacterInformation.Speed > 150.0f; }

    /** Only perform a Rotate In Place Check if the character is Aiming or in First Person. */
    UFUNCTION(BlueprintCallable, Category = "ALS|Grounded")
    protected bool CanRotateInPlace() const { return RotationMode == EALSRotationMode::Aiming || CharacterInformation.ViewMode == EALSViewMode::FirstPerson; }

    /**
     * Only perform a Turn In Place check if the character is looking toward the camera in Third Person,
     * and if the "Enable Transition" curve is fully weighted. The Enable_Transition curve is modified within certain
     * states of the AnimBP so that the character can only turn while in those states..
     */
    UFUNCTION(BlueprintCallable, Category = "ALS|Grounded")
    protected bool CanTurnInPlace() const {
        return RotationMode == EALSRotationMode::LookingDirection && CharacterInformation.ViewMode == EALSViewMode::ThirdPerson && GetCurveValue(NAME_Enable_Transition) >= 0.99;
    }

    /**
     * Only perform a Dynamic Transition check if the "Enable Transition" curve is fully weighted.
     * The Enable_Transition curve is modified within certain states of the AnimBP so
     * that the character can only transition while in those states.
     */
    UFUNCTION(BlueprintCallable, Category = "ALS|Grounded")
    protected bool CanDynamicTransition() const { return GetCurveValue(NAME_Enable_Transition) >= 0.99; }

    UFUNCTION()
    private void PlayDynamicTransitionDelay() { bCanPlayDynamicTransition = true; }

    UFUNCTION()
    private void OnJumpedDelay() { InAir.bJumped = false; }

    UFUNCTION()
    private void OnPivotDelay() { Grounded.bPivot = false; }

    /** Update Values */

    private void UpdateAimingValues(float DeltaTimeSeconds) {
        // Interp the Aiming Rotation value to achieve smooth aiming rotation changes.
        // Interpolating the rotation before calculating the angle ensures the value is not affected by changes
        // in actor rotation, allowing slow aiming rotation changes with fast actor rotation changes.

        AimingValues.SmoothedAimingRotation = Math::RInterpTo(AimingValues.SmoothedAimingRotation, CharacterInformation.AimingRotation, DeltaTimeSeconds, Config.SmoothedAimingRotationInterpSpeed);

        // Calculate the Aiming angle and Smoothed Aiming Angle by getting
        // the delta between the aiming rotation and the actor rotation.
        FRotator Delta = CharacterInformation.AimingRotation - CharacterInformation.CharacterActorRotation;
        Delta.Normalize();
        AimingValues.AimingAngle.X = Delta.Yaw;
        AimingValues.AimingAngle.Y = Delta.Pitch;

        Delta = AimingValues.SmoothedAimingRotation - CharacterInformation.CharacterActorRotation;
        Delta.Normalize();
        SmoothedAimingAngle.X = Delta.Yaw;
        SmoothedAimingAngle.Y = Delta.Pitch;

        if (RotationMode != EALSRotationMode::VelocityDirection) {
            // Clamp the Aiming Pitch Angle to a range of 1 to 0 for use in the vertical aim sweeps.
            AimingValues.AimSweepTime = Math::GetMappedRangeValueClamped(FVector2D(-90.0f, 90.0), FVector2D(1.0f, 0.0), AimingValues.AimingAngle.Y);

            // Use the Aiming Yaw Angle divided by the number of spine+pelvis bones to get the amount of spine rotation
            // needed to remain facing the camera direction.
            AimingValues.SpineRotation.Roll = 0.0f;
            AimingValues.SpineRotation.Pitch = 0.0f;
            AimingValues.SpineRotation.Yaw = AimingValues.AimingAngle.X / 4.0f;

        } else if (CharacterInformation.bHasMovementInput) {
            // Get the delta between the Movement Input rotation and Actor rotation and map it to a range of 0-1.
            // This value is used in the aim offset behavior to make the character look toward the Movement Input.
            Delta = CharacterInformation.MovementInput.ToOrientationRotator() - CharacterInformation.CharacterActorRotation;
            Delta.Normalize();
            const float InterpTarget = Math::GetMappedRangeValueClamped(FVector2D(-180.0, 180.0), FVector2D(0.0f, 1.0), Delta.Yaw);

            AimingValues.InputYawOffsetTime = Math::FInterpTo(AimingValues.InputYawOffsetTime, InterpTarget, DeltaTimeSeconds, Config.InputYawOffsetInterpSpeed);
        }

        // Separate the Aiming Yaw Angle into 3 separate Yaw Times. These 3 values are used in the Aim Offset behavior
        // to improve the blending of the aim offset when rotating completely around the character.
        // This allows you to keep the aiming responsive but still smoothly blend from left to right or right to left.
        AimingValues.LeftYawTime = Math::GetMappedRangeValueClamped(FVector2D(0.0f, 180.0), FVector2D(0.5f, 0.0), Math::Abs(SmoothedAimingAngle.X));
        AimingValues.RightYawTime = Math::GetMappedRangeValueClamped(FVector2D(0.0f, 180.0f), FVector2D(0.5f, 1.0f), Math::Abs(SmoothedAimingAngle.X));
        AimingValues.ForwardYawTime = Math::GetMappedRangeValueClamped(FVector2D(-180.0f, 180.0f), FVector2D(0.0f, 1.0f), SmoothedAimingAngle.X);
    }

    private void UpdateLayerValues() {
        // Get the Aim Offset weight by getting the opposite of the Aim Offset Mask.
        LayerBlendingValues.EnableAimOffset = Math::Lerp(1.0f, 0.0f, GetCurveValue(NAME_Mask_AimOffset));

        // Set the Base Pose weights
        LayerBlendingValues.BasePose_N = GetCurveValue(NAME_BasePose_N);
        LayerBlendingValues.BasePose_CLF = GetCurveValue(NAME_BasePose_CLF);

        // Set the Additive amount weights for each body part
        LayerBlendingValues.Spine_Add = GetCurveValue(NAME_Layering_Spine_Add);
        LayerBlendingValues.Head_Add = GetCurveValue(NAME_Layering_Head_Add);
        LayerBlendingValues.Arm_L_Add = GetCurveValue(NAME_Layering_Arm_L_Add);
        LayerBlendingValues.Arm_R_Add = GetCurveValue(NAME_Layering_Arm_R_Add);

        // Set the Hand Override weights
        LayerBlendingValues.Hand_R = GetCurveValue(NAME_Layering_Hand_R);
        LayerBlendingValues.Hand_L = GetCurveValue(NAME_Layering_Hand_L);

        // Blend and set the Hand IK weights to ensure they only are weighted if allowed by the Arm layers.
        LayerBlendingValues.EnableHandIK_L = Math::Lerp(0.0f, GetCurveValue(NAME_Enable_HandIK_L), GetCurveValue(NAME_Layering_Arm_L));
        LayerBlendingValues.EnableHandIK_R = Math::Lerp(0.0f, GetCurveValue(NAME_Enable_HandIK_R), GetCurveValue(NAME_Layering_Arm_R));

        // Set whether the arms should blend in mesh space or local space.
        // The Mesh space weight will always be 1 unless the Local Space (LS) curve is fully weighted.
        LayerBlendingValues.Arm_L_LS = GetCurveValue(NAME_Layering_Arm_L_LS);
        LayerBlendingValues.Arm_L_MS = 1.0f - Math::FloorToInt(LayerBlendingValues.Arm_L_LS);
        LayerBlendingValues.Arm_R_LS = GetCurveValue(NAME_Layering_Arm_R_LS);
        LayerBlendingValues.Arm_R_MS = 1.0f - Math::FloorToInt(LayerBlendingValues.Arm_R_LS);
    }

    private void UpdateFootIK(float DeltaTimeSeconds) {
        FVector FootOffsetLTarget = FVector::ZeroVector;
        FVector FootOffsetRTarget = FVector::ZeroVector;

        // Update Foot Locking values. TODO: check do we need when: sprinting jumping ragdoll
        SetFootLocking(DeltaTimeSeconds,
                       NAME_Enable_FootIK_L,
                       NAME_FootLock_L,
                       IkFootL_BoneName,
                       FootIKValues.FootLock_L_Alpha,
                       FootIKValues.UseFootLockCurve_L,
                       FootIKValues.FootLock_L_Location,
                       FootIKValues.FootLock_L_Rotation);

        SetFootLocking(DeltaTimeSeconds,
                       NAME_Enable_FootIK_R,
                       NAME_FootLock_R,
                       IkFootR_BoneName,
                       FootIKValues.FootLock_R_Alpha,
                       FootIKValues.UseFootLockCurve_R,
                       FootIKValues.FootLock_R_Location,
                       FootIKValues.FootLock_R_Rotation);

        if (MovementState == EALSMovementState::InAir) {
            // Reset IK Offsets if In Air
            SetPelvisIKOffset(DeltaTimeSeconds, FVector::ZeroVector, FVector::ZeroVector);
            ResetIKOffsets(DeltaTimeSeconds);

        } else if (MovementState != EALSMovementState::Ragdoll) {
            // Update all Foot Lock and Foot Offset values when not In Air
            SetFootOffsets(DeltaTimeSeconds,
                           NAME_Enable_FootIK_L,
                           IkFootL_BoneName,
                           NAME__ALSCharacterAnimInstance__root,
                           FootOffsetLTarget,
                           FootIKValues.FootOffset_L_Location,
                           FootIKValues.FootOffset_L_Rotation);

            SetFootOffsets(DeltaTimeSeconds,
                           NAME_Enable_FootIK_R,
                           IkFootR_BoneName,
                           NAME__ALSCharacterAnimInstance__root,
                           FootOffsetRTarget,
                           FootIKValues.FootOffset_R_Location,
                           FootIKValues.FootOffset_R_Rotation);

            SetPelvisIKOffset(DeltaTimeSeconds, FootOffsetLTarget, FootOffsetRTarget);
        }
    }

    private void UpdateMovementValues(float DeltaTimeSeconds) {
        // Interp and set the Velocity Blend.
        const FALSVelocityBlend TargetBlend = CalculateVelocityBlend();
        VelocityBlend.F = Math::FInterpTo(VelocityBlend.F, TargetBlend.F, DeltaTimeSeconds, Config.VelocityBlendInterpSpeed);
        VelocityBlend.B = Math::FInterpTo(VelocityBlend.B, TargetBlend.B, DeltaTimeSeconds, Config.VelocityBlendInterpSpeed);
        VelocityBlend.L = Math::FInterpTo(VelocityBlend.L, TargetBlend.L, DeltaTimeSeconds, Config.VelocityBlendInterpSpeed);
        VelocityBlend.R = Math::FInterpTo(VelocityBlend.R, TargetBlend.R, DeltaTimeSeconds, Config.VelocityBlendInterpSpeed);

        // Set the Diagonal Scale Amount.
        Grounded.DiagonalScaleAmount = CalculateDiagonalScaleAmount();

        // Set the Relative Acceleration Amount and Interp the Lean Amount.
        RelativeAccelerationAmount = CalculateRelativeAccelerationAmount();
        LeanAmount.LR = Math::FInterpTo(LeanAmount.LR, RelativeAccelerationAmount.Y, DeltaTimeSeconds, Config.GroundedLeanInterpSpeed);
        LeanAmount.FB = Math::FInterpTo(LeanAmount.FB, RelativeAccelerationAmount.X, DeltaTimeSeconds, Config.GroundedLeanInterpSpeed);

        // Set the Walk Run Blend
        Grounded.WalkRunBlend = CalculateWalkRunBlend();

        // Set the Stride Blend
        Grounded.StrideBlend = CalculateStrideBlend();

        // Set the Standing and Crouching Play Rates
        Grounded.StandingPlayRate = CalculateStandingPlayRate();
        Grounded.CrouchingPlayRate = CalculateCrouchingPlayRate();
    }

    private void UpdateRotationValues() {
        // Set the Movement Direction
        MovementDirection = CalculateMovementDirection();

        // Set the Yaw Offsets. These values influence the "YawOffset" curve in the AnimGraph and are used to offset
        // the characters rotation for more natural movement. The curves allow for fine control over how the offset
        // behaves for each movement direction.
        FRotator Delta = CharacterInformation.Velocity.ToOrientationRotator() - CharacterInformation.AimingRotation;
        Delta.Normalize();

        const FVector FBOffset = YawOffset_FB.GetVectorValue(Delta.Yaw);
        Grounded.FYaw = FBOffset.X;
        Grounded.BYaw = FBOffset.Y;

        const FVector LROffset = YawOffset_LR.GetVectorValue(Delta.Yaw);
        Grounded.LYaw = LROffset.X;
        Grounded.RYaw = LROffset.Y;
    }

    private void UpdateInAirValues(float DeltaTimeSeconds) {
        // Update the fall speed. Setting this value only while in the air allows you to use it within the AnimGraph for the landing strength.
        // If not, the Z velocity would return to 0 on landing.
        InAir.FallSpeed = CharacterInformation.Velocity.Z;

        // Set the Land Prediction weight.
        InAir.LandPrediction = CalculateLandPrediction();

        // Interp and set the In Air Lean Amount
        const FALSLeanAmount InAirLeanAmount = CalculateAirLeanAmount();
        LeanAmount.LR = Math::FInterpTo(LeanAmount.LR, InAirLeanAmount.LR, DeltaTimeSeconds, Config.GroundedLeanInterpSpeed);
        LeanAmount.FB = Math::FInterpTo(LeanAmount.FB, InAirLeanAmount.FB, DeltaTimeSeconds, Config.GroundedLeanInterpSpeed);
    }

    private void UpdateRagdollValues() {
        // Scale the Flail Rate by the velocity length. The faster the ragdoll moves, the faster the character will flail.
        const float VelocityLength = GetOwningComponent().GetPhysicsLinearVelocity(NAME__ALSCharacterAnimInstance__root).Size();
        FlailRate = Math::GetMappedRangeValueClamped(FVector2D(0.0f, 1000.0), FVector2D(0.0f, 1.0), VelocityLength);
    }

    /** Foot IK */

    private void SetFootLocking(
        float DeltaTimeSeconds, FName EnableFootIKCurve, FName FootLockCurve, FName IKFootBone, float& CurFootLockAlpha, bool& UseFootLockCurve, FVector& CurFootLockLoc, FRotator& CurFootLockRot) {

        if (GetCurveValue(EnableFootIKCurve) <= 0.0)
            return;

        // Step 1: Set Local FootLock Curve value
        float32 FootLockCurveVal;

        if (UseFootLockCurve) {
            UseFootLockCurve = Math::Abs(GetCurveValue(NAME__ALSCharacterAnimInstance__RotationAmount)) <= 0.001 || Character.GetLocalRole() != ENetRole::ROLE_AutonomousProxy;
            // TODO: test
            FootLockCurveVal = GetCurveValue(FootLockCurve); // * (1.f / GetOwningComponent().AnimUpdateRateParams.UpdateRate);
        } else {
            UseFootLockCurve = GetCurveValue(FootLockCurve) >= 0.99f;
            FootLockCurveVal = 0.0f;
        }

        // Step 2: Only update the FootLock Alpha if the new value is less than the current, or it equals 1. This makes it
        // so that the foot can only blend out of the locked position or lock to a new position, and never blend in.
        if (FootLockCurveVal >= 0.99f || FootLockCurveVal < CurFootLockAlpha) {
            CurFootLockAlpha = FootLockCurveVal;
        }

        // Step 3: If the Foot Lock curve equals 1, save the new lock location and rotation in component space as the target.
        if (CurFootLockAlpha >= 0.99f) {
            const FTransform OwnerTransform = GetOwningComponent().GetSocketTransform(IKFootBone, ERelativeTransformSpace::RTS_Component);
            CurFootLockLoc = OwnerTransform.GetLocation();
            CurFootLockRot = OwnerTransform.Rotator();
        }

        // Step 4: If the Foot Lock Alpha has a weight,
        // update the Foot Lock offsets to keep the foot planted in place while the capsule moves.
        if (CurFootLockAlpha > 0.0f) {
            SetFootLockOffsets(DeltaTimeSeconds, CurFootLockLoc, CurFootLockRot);
        }
    }

    private void SetFootLockOffsets(float DeltaTimeSeconds, FVector& LocalLoc, FRotator& LocalRot) {
        FRotator RotationDifference = FRotator::ZeroRotator;
        // Use the delta between the current and last updated rotation to find how much the foot should be rotated
        // to remain planted on the ground.
        if (Character.CharacterMovement.IsMovingOnGround()) {
            RotationDifference = CharacterInformation.CharacterActorRotation - Character.CharacterMovement.GetLastUpdateRotation();
            RotationDifference.Normalize();
        }

        // Get the distance traveled between frames relative to the mesh rotation
        // to find how much the foot should be offset to remain planted on the ground.
        const FVector LocationDifference = GetOwningComponent().GetWorldRotation().UnrotateVector(CharacterInformation.Velocity * DeltaTimeSeconds);

        // Subtract the location difference from the current local location and rotate
        // it by the rotation difference to keep the foot planted in component space.
        LocalLoc = (LocalLoc - LocationDifference).RotateAngleAxis(RotationDifference.Yaw, FVector::DownVector);

        // Subtract the Rotation Difference from the current Local Rotation to get the new local rotation.
        FRotator Delta = LocalRot - RotationDifference;
        Delta.Normalize();
        LocalRot = Delta;
    }

    private void SetPelvisIKOffset(float DeltaTimeSeconds, FVector FootOffsetLTarget, FVector FootOffsetRTarget) {
        // Calculate the Pelvis Alpha by finding the average Foot IK weight. If the alpha is 0, clear the offset.
        FootIKValues.PelvisAlpha = (GetCurveValue(NAME_Enable_FootIK_L) + GetCurveValue(NAME_Enable_FootIK_R)) / 2.0f;

        if (FootIKValues.PelvisAlpha > 0.0f) {
            // Step 1: Set the new Pelvis Target to be the lowest Foot Offset
            const FVector PelvisTarget = FootOffsetLTarget.Z < FootOffsetRTarget.Z ? FootOffsetLTarget : FootOffsetRTarget;

            // Step 2: Interp the Current Pelvis Offset to the new target value.
            // Interpolate at different speeds based on whether the new target is above or below the current one.
            const float InterpSpeed = PelvisTarget.Z > FootIKValues.PelvisOffset.Z ? 10.0f : 15.0f;
            FootIKValues.PelvisOffset = Math::VInterpTo(FootIKValues.PelvisOffset, PelvisTarget, DeltaTimeSeconds, InterpSpeed);
        } else {
            FootIKValues.PelvisOffset = FVector::ZeroVector;
        }
    }

    private void ResetIKOffsets(float DeltaTimeSeconds) {
        // Interp Foot IK offsets back to 0
        FootIKValues.FootOffset_L_Location = Math::VInterpTo(FootIKValues.FootOffset_L_Location, FVector::ZeroVector, DeltaTimeSeconds, 15.0f);
        FootIKValues.FootOffset_R_Location = Math::VInterpTo(FootIKValues.FootOffset_R_Location, FVector::ZeroVector, DeltaTimeSeconds, 15.0f);
        FootIKValues.FootOffset_L_Rotation = Math::RInterpTo(FootIKValues.FootOffset_L_Rotation, FRotator::ZeroRotator, DeltaTimeSeconds, 15.0f);
        FootIKValues.FootOffset_R_Rotation = Math::RInterpTo(FootIKValues.FootOffset_R_Rotation, FRotator::ZeroRotator, DeltaTimeSeconds, 15.0f);
    }

    private void SetFootOffsets(float DeltaTimeSeconds, FName EnableFootIKCurve, FName IKFootBone, FName RootBone, FVector& CurLocationTarget, FVector& CurLocationOffset, FRotator& CurRotationOffset) {
        // Only update Foot IK offset values if the Foot IK curve has a weight. If it equals 0, clear the offset values.
        if (GetCurveValue(EnableFootIKCurve) <= 0) {
            CurLocationOffset = FVector::ZeroVector;
            CurRotationOffset = FRotator::ZeroRotator;
            return;
        }

        // Step 1: Trace downward from the foot location to find the geometry.
        // If the surface is walkable, save the Impact Location and Normal.
        USkeletalMeshComponent OwnerComp = GetOwningComponent();
        FVector IKFootFloorLoc = OwnerComp.GetSocketLocation(IKFootBone);
        IKFootFloorLoc.Z = OwnerComp.GetSocketLocation(RootBone).Z;

        FCollisionQueryParams Params;
        Params.AddIgnoredActor(Character);

        const FVector TraceStart = IKFootFloorLoc + FVector(0.0, 0.0, Config.IK_TraceDistanceAboveFoot);
        const FVector TraceEnd = IKFootFloorLoc - FVector(0.0, 0.0, Config.IK_TraceDistanceBelowFoot);

        FHitResult HitResult;
        const bool bHit = System::LineTraceSingleByChannel(HitResult, TraceStart, TraceEnd, ECollisionChannel::ECC_Visibility, Params);

        if (ALSDebugComponent.isValid() && ALSDebugComponent.bShowTraces) {
            DebugUtils::DrawDebugLineTraceSingle(TraceStart, TraceEnd, EDrawDebugTrace::ForOneFrame, bHit, HitResult, FLinearColor::Red, FLinearColor::Green, 5.0f);
        }

        FRotator TargetRotOffset = FRotator::ZeroRotator;
        if (Character.CharacterMovement.IsWalkable(HitResult)) {
            FVector ImpactPoint = HitResult.ImpactPoint;
            FVector ImpactNormal = HitResult.ImpactNormal;

            // Step 1.1: Find the difference in location from the Impact point and the expected (flat) floor location.
            // These values are offset by the normal multiplied by the
            // foot height to get better behavior on angled surfaces.
            CurLocationTarget = (ImpactPoint + ImpactNormal * Config.FootHeight) - (IKFootFloorLoc + FVector(0, 0, Config.FootHeight));

            // Step 1.2: Calculate the Rotation offset by getting the Atan2 of the Impact Normal.
            TargetRotOffset.Pitch = -Math::RadiansToDegrees(Math::Atan2(ImpactNormal.X, ImpactNormal.Z));
            TargetRotOffset.Roll = Math::RadiansToDegrees(Math::Atan2(ImpactNormal.Y, ImpactNormal.Z));
        }

        // Step 2: Interp the Current Location Offset to the new target value.
        // Interpolate at different speeds based on whether the new target is above or below the current one.
        const float InterpSpeed = CurLocationOffset.Z > CurLocationTarget.Z ? 30.f : 15.0f;
        CurLocationOffset = Math::VInterpTo(CurLocationOffset, CurLocationTarget, DeltaTimeSeconds, InterpSpeed);

        // Step 3: Interp the Current Rotation Offset to the new target value.
        CurRotationOffset = Math::RInterpTo(CurRotationOffset, TargetRotOffset, DeltaTimeSeconds, 30.0f);
    }

    /** Grounded */

    private void RotateInPlaceCheck() {
        // Step 1: Check if the character should rotate left or right by checking if the Aiming Angle exceeds the threshold.
        Grounded.bRotateL = AimingValues.AimingAngle.X < RotateInPlace.RotateMinThreshold;
        Grounded.bRotateR = AimingValues.AimingAngle.X > RotateInPlace.RotateMaxThreshold;

        // Step 2: If the character should be rotating, set the Rotate Rate to scale with the Aim Yaw Rate.
        // This makes the character rotate faster when moving the camera faster.
        if (Grounded.bRotateL || Grounded.bRotateR) {
            Grounded.RotateRate = Math::GetMappedRangeValueClamped(FVector2D(RotateInPlace.AimYawRateMinRange, RotateInPlace.AimYawRateMaxRange),
                                                                   FVector2D(RotateInPlace.MinPlayRate, RotateInPlace.MaxPlayRate),
                                                                   CharacterInformation.AimYawRate);
        }
    }

    private void TurnInPlaceCheck(float DeltaTimeSeconds) {
        // Step 1: Check if Aiming angle is outside of the Turn Check Min Angle, and if the Aim Yaw Rate is below the Aim Yaw Rate Limit.
        // If so, begin counting the Elapsed Delay Time. If not, reset the Elapsed Delay Time.
        // This ensures the conditions remain true for a sustained period of time before turning in place.
        if (Math::Abs(AimingValues.AimingAngle.X) <= TurnInPlaceValues.TurnCheckMinAngle || CharacterInformation.AimYawRate >= TurnInPlaceValues.AimYawRateLimit) {
            TurnInPlaceValues.ElapsedDelayTime = 0.0f;
            return;
        }

        TurnInPlaceValues.ElapsedDelayTime += DeltaTimeSeconds;
        const float ClampedAimAngle = Math::GetMappedRangeValueClamped(FVector2D(TurnInPlaceValues.TurnCheckMinAngle, 180.0),
                                                                       FVector2D(TurnInPlaceValues.MinAngleDelay, TurnInPlaceValues.MaxAngleDelay),
                                                                       AimingValues.AimingAngle.X);

        // Step 2: Check if the Elapsed Delay time exceeds the set delay (mapped to the turn angle range). If so, trigger a Turn In Place.
        if (TurnInPlaceValues.ElapsedDelayTime > ClampedAimAngle) {
            FRotator TurnInPlaceYawRot = CharacterInformation.AimingRotation;
            TurnInPlaceYawRot.Roll = 0.0f;
            TurnInPlaceYawRot.Pitch = 0.0f;
            TurnInPlace(TurnInPlaceYawRot, 1.0f, 0.0, false);
        }
    }

    private void DynamicTransitionCheck() {
        // Check each foot to see if the location difference between the IK_Foot bone and its desired / target location
        // (determined via a virtual bone) exceeds a threshold. If it does, play an additive transition animation on that foot.
        // The currently set transition plays the second half of a 2 foot transition animation, so that only a single foot moves.
        // Because only the IK_Foot bone can be locked, the separate virtual bone allows the system to know its desired location when locked.
        FTransform SocketTransformA = GetOwningComponent().GetSocketTransform(IkFootL_BoneName, ERelativeTransformSpace::RTS_Component);
        FTransform SocketTransformB = GetOwningComponent().GetSocketTransform(NAME_VB___foot_target_l, ERelativeTransformSpace::RTS_Component);

        float Distance = (SocketTransformB.GetLocation() - SocketTransformA.GetLocation()).Size();
        if (Distance > Config.DynamicTransitionThreshold) {
            FALSDynamicMontageParams Params;
            Params.Animation = TransitionAnim_R;
            Params.BlendInTime = 0.2f;
            Params.BlendOutTime = 0.2f;
            Params.PlayRate = 1.5f;
            Params.StartTime = 0.8f;
            PlayDynamicTransition(0.1f, Params);
        }

        SocketTransformA = GetOwningComponent().GetSocketTransform(IkFootR_BoneName, ERelativeTransformSpace::RTS_Component);
        SocketTransformB = GetOwningComponent().GetSocketTransform(NAME_VB___foot_target_r, ERelativeTransformSpace::RTS_Component);

        Distance = (SocketTransformB.GetLocation() - SocketTransformA.GetLocation()).Size();
        if (Distance > Config.DynamicTransitionThreshold) {
            FALSDynamicMontageParams Params;
            Params.Animation = TransitionAnim_L;
            Params.BlendInTime = 0.2f;
            Params.BlendOutTime = 0.2f;
            Params.PlayRate = 1.5f;
            Params.StartTime = 0.8f;
            PlayDynamicTransition(0.1, Params);
        }
    }

    private FALSVelocityBlend CalculateVelocityBlend() const {
        // Calculate the Velocity Blend. This value represents the velocity amount of the actor in each direction (normalized so that
        // diagonals equal .5 for each direction), and is used in a BlendMulti node to produce better
        // directional blending than a standard blendspace.
        const FVector LocRelativeVelocityDir = CharacterInformation.CharacterActorRotation.UnrotateVector(CharacterInformation.Velocity.GetSafeNormal(0.1f));
        const float Sum = Math::Abs(LocRelativeVelocityDir.X) + Math::Abs(LocRelativeVelocityDir.Y) + Math::Abs(LocRelativeVelocityDir.Z);
        const FVector RelativeDir = LocRelativeVelocityDir / Sum;

        FALSVelocityBlend Result;
        Result.F = Math::Clamp(RelativeDir.X, 0.0f, 1.0f);
        Result.B = Math::Abs(Math::Clamp(RelativeDir.X, -1.0f, 0.0f));
        Result.L = Math::Abs(Math::Clamp(RelativeDir.Y, -1.0f, 0.0f));
        Result.R = Math::Clamp(RelativeDir.Y, 0.0f, 1.0f);

        return Result;
    }

    private void TurnInPlace(FRotator TargetRotation, float PlayRateScale, float StartTime, bool OverrideCurrent) {
        // Step 1: Set Turn Angle
        FRotator Delta = TargetRotation - CharacterInformation.CharacterActorRotation;
        Delta.Normalize();
        const float TurnAngle = Delta.Yaw;

        // Step 2: Choose Turn Asset based on the Turn Angle and Stance
        FALSTurnInPlaceAsset TargetTurnAsset;
        if (Stance == EALSStance::Standing) {
            if (Math::Abs(TurnAngle) < TurnInPlaceValues.Turn180Threshold) {
                TargetTurnAsset = TurnAngle < 0.0f ? TurnInPlaceValues.N_TurnIP_L90 : TurnInPlaceValues.N_TurnIP_R90;
            } else {
                TargetTurnAsset = TurnAngle < 0.0f ? TurnInPlaceValues.N_TurnIP_L180 : TurnInPlaceValues.N_TurnIP_R180;
            }
        } else {
            if (Math::Abs(TurnAngle) < TurnInPlaceValues.Turn180Threshold) {
                TargetTurnAsset = TurnAngle < 0.0f ? TurnInPlaceValues.CLF_TurnIP_L90 : TurnInPlaceValues.CLF_TurnIP_R90;
            } else {
                TargetTurnAsset = TurnAngle < 0.0f ? TurnInPlaceValues.CLF_TurnIP_L180 : TurnInPlaceValues.CLF_TurnIP_R180;
            }
        }

        // Step 3: If the Target Turn Animation is not playing or set to be overriden, play the turn animation as a dynamic montage.
        if (!OverrideCurrent && IsPlayingSlotAnimation(TargetTurnAsset.Animation, TargetTurnAsset.SlotName)) {
            return;
        }
        PlaySlotAnimationAsDynamicMontage(TargetTurnAsset.Animation, TargetTurnAsset.SlotName, 0.2f, 0.2f, TargetTurnAsset.PlayRate * PlayRateScale, 1, 0.0f, StartTime);

        // Step 4: Scale the rotation amount (gets scaled in AnimGraph) to compensate for turn angle (If Allowed) and play rate.
        if (TargetTurnAsset.ScaleTurnAngle) {
            Grounded.RotationScale = (TurnAngle / TargetTurnAsset.AnimatedAngle) * TargetTurnAsset.PlayRate * PlayRateScale;
        } else {
            Grounded.RotationScale = TargetTurnAsset.PlayRate * PlayRateScale;
        }
    }

    /** Movement */

    private FVector CalculateRelativeAccelerationAmount() const {
        // Calculate the Relative Acceleration Amount. This value represents the current amount of acceleration / deceleration
        // relative to the actor rotation. It is normalized to a range of -1 to 1 so that -1 equals the Max Braking Deceleration,
        // and 1 equals the Max Acceleration of the Character Movement Component.
        float Acc;
        if (CharacterInformation.Acceleration.DotProduct(CharacterInformation.Velocity) > 0.0f) {
            Acc = Character.CharacterMovement.GetMaxAcceleration();
        } else {
            Acc = Character.CharacterMovement.GetMaxBrakingDeceleration();
        }

        return CharacterInformation.CharacterActorRotation.UnrotateVector(CharacterInformation.Acceleration.GetClampedToMaxSize(Acc) / Acc);
    }

    private float CalculateStrideBlend() const {
        // Calculate the Stride Blend. This value is used within the blendspaces to scale the stride (distance feet travel)
        // so that the character can walk or run at different movement speeds.
        // It also allows the walk or run gait animations to blend independently while still matching the animation speed to
        // the movement speed, preventing the character from needing to play a half walk+half run blend.
        // The curves are used to map the stride amount to the speed for maximum control.
        const float CurveTime = CharacterInformation.Speed / GetOwningComponent().GetWorldScale().Z;
        const float ClampedGait = GetAnimCurveClamped(NAME_W_Gait, -1.0, 0.0f, 1.0);
        const float LerpedStrideBlend = Math::Lerp(StrideBlend_N_Walk.GetFloatValue(CurveTime), StrideBlend_N_Run.GetFloatValue(CurveTime), ClampedGait);

        return Math::Lerp(LerpedStrideBlend, StrideBlend_C_Walk.GetFloatValue(CharacterInformation.Speed), GetCurveValue(NAME_BasePose_CLF));
    }

    private float CalculateWalkRunBlend() const {
        // Calculate the Walk Run Blend. This value is used within the Blendspaces to blend between walking and running.
        return Gait == EALSGait::Walking ? 0.0f : 1.0;
    }

    private float CalculateStandingPlayRate() const {
        // Calculate the Play Rate by dividing the Character's speed by the Animated Speed for each gait.
        // The lerps are determined by the "W_Gait" anim curve that exists on every locomotion cycle so
        // that the play rate is always in sync with the currently blended animation.
        // The value is also divided by the Stride Blend and the mesh scale so that the play rate increases as the stride or scale gets smaller
        const float LerpedSpeed =
            Math::Lerp(CharacterInformation.Speed / Config.AnimatedWalkSpeed, CharacterInformation.Speed / Config.AnimatedRunSpeed, GetAnimCurveClamped(NAME_W_Gait, -1.0f, 0.0f, 1.0f));

        const float SprintAffectedSpeed = Math::Lerp(LerpedSpeed, CharacterInformation.Speed / Config.AnimatedSprintSpeed, GetAnimCurveClamped(NAME_W_Gait, -2.0f, 0.0f, 1.0f));

        return Math::Clamp((SprintAffectedSpeed / Grounded.StrideBlend) / GetOwningComponent().GetWorldScale().Z, 0.0f, 3.0f);
    }

    private float CalculateDiagonalScaleAmount() const {
        // Calculate the Diagonal Scale Amount. This value is used to scale the Foot IK Root bone to make the Foot IK bones
        // cover more distance on the diagonal blends. Without scaling, the feet would not move far enough on the diagonal
        // direction due to the linear translational blending of the IK bones. The curve is used to easily map the value.
        return DiagonalScaleAmountCurve.GetFloatValue(Math::Abs(VelocityBlend.F + VelocityBlend.B));
    }

    private float CalculateCrouchingPlayRate() const {
        // Calculate the Crouching Play Rate by dividing the Character's speed by the Animated Speed.
        // This value needs to be separate from the standing play rate to improve the blend from crouch to stand while in motion.
        return Math::Clamp(CharacterInformation.Speed / Config.AnimatedCrouchSpeed / Grounded.StrideBlend / GetOwningComponent().GetWorldScale().Z, 0.0f, 2.0f);
    }

    private float CalculateLandPrediction() const {
        // Calculate the land prediction weight by tracing in the velocity direction to find a walkable surface the character
        // is falling toward, and getting the 'Time' (range of 0-1, 1 being maximum, 0 being about to land) till impact.
        // The Land Prediction Curve is used to control how the time affects the final weight for a smooth blend.
        if (InAir.FallSpeed >= -200.0f) {
            return 0.0f;
        }

        const UCapsuleComponent CapsuleComp = Character.CapsuleComponent;
        const FVector CapsuleWorldLoc = CapsuleComp.GetWorldLocation();
        const float VelocityZ = CharacterInformation.Velocity.Z;
        FVector VelocityClamped = CharacterInformation.Velocity;
        VelocityClamped.Z = Math::Clamp(VelocityZ, -4000.0f, -200.0f);
        VelocityClamped.Normalize(SMALL_NUMBER);

        const FVector TraceLength = VelocityClamped * Math::GetMappedRangeValueClamped(FVector2D(0.0f, -4000.0), FVector2D(50.0f, 2000.0), VelocityZ);

        FCollisionQueryParams Params;
        Params.AddIgnoredActor(Character);

        FHitResult HitResult;
        const FCollisionShape CapsuleCollisionShape = FCollisionShape::MakeCapsule(CapsuleComp.GetUnscaledCapsuleRadius(), CapsuleComp.GetUnscaledCapsuleHalfHeight());
        const bool bHit = System::SweepSingleByChannel(HitResult, CapsuleWorldLoc, CapsuleWorldLoc + TraceLength, FQuat::Identity, ECollisionChannel::ECC_Visibility, CapsuleCollisionShape, Params);

        if (ALSDebugComponent.isValid() && ALSDebugComponent.bShowTraces) {
            DebugUtils::DrawDebugCapsuleTraceSingle(CapsuleWorldLoc,
                                                    CapsuleWorldLoc + TraceLength,
                                                    CapsuleCollisionShape,
                                                    EDrawDebugTrace::ForOneFrame,
                                                    bHit,
                                                    HitResult,
                                                    FLinearColor::Red,
                                                    FLinearColor::Green,
                                                    5.0f);
        }

        if (Character.CharacterMovement.IsWalkable(HitResult)) {
            return Math::Lerp(LandPredictionCurve.GetFloatValue(HitResult.Time), 0.0f, GetCurveValue(NAME_Mask_LandPrediction));
        }

        return 0.0;
    }

    private FALSLeanAmount CalculateAirLeanAmount() const {
        // Use the relative Velocity direction and amount to determine how much the character should lean while in air.
        // The Lean In Air curve gets the Fall Speed and is used as a multiplier to smoothly reverse the leaning direction
        // when transitioning from moving upwards to moving downwards.
        FALSLeanAmount CalcLeanAmount;

        const FVector UnrotatedVel = CharacterInformation.CharacterActorRotation.UnrotateVector(CharacterInformation.Velocity) / 350.0;
        FVector2D InversedVect(UnrotatedVel.Y, UnrotatedVel.X);
        InversedVect *= LeanInAirCurve.GetFloatValue(InAir.FallSpeed);
        CalcLeanAmount.LR = InversedVect.X;
        CalcLeanAmount.FB = InversedVect.Y;

        return CalcLeanAmount;
    }

    private EALSMovementDirection CalculateMovementDirection() const {
        // Calculate the Movement Direction. This value represents the direction the character is moving relative to the camera
        // during the Looking Direction / Aiming rotation modes, and is used in the Cycle Blending Anim Layers to blend to the
        // appropriate directional states.
        if (Gait == EALSGait::Sprinting || RotationMode == EALSRotationMode::VelocityDirection) {
            return EALSMovementDirection::Forward;
        }

        FRotator Delta = CharacterInformation.Velocity.ToOrientationRotator() - CharacterInformation.AimingRotation;
        Delta.Normalize();

        return ALSMath::CalculateQuadrant(MovementDirection, 70.0f, -70.0f, 110.0f, -110.0f, 5.0f, Delta.Yaw);
    }

    /** Util */

    private float GetAnimCurveClamped(const FName& CurveName, float Bias, float ClampMin, float ClampMax) const { return Math::Clamp(GetCurveValue(CurveName) + Bias, ClampMin, ClampMax); }

    /* Transition functions */

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool CanLandToGrounded() const { return MovementState != EALSMovementState::Grounded || Stance != EALSStance::Standing; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsAiming() const { return RotationMode == EALSRotationMode::Aiming; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsRotationVelocityDirection() const { return RotationMode == EALSRotationMode::VelocityDirection; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsInAir() const { return MovementState == EALSMovementState::InAir; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsRagdoll() const { return MovementState == EALSMovementState::Ragdoll; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsGrounded() const { return MovementState == EALSMovementState::Grounded; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsSprinting() const { return Gait == EALSGait::Sprinting; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsMovingBackward() const { return MovementDirection == EALSMovementDirection::Backward; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsMovingForward() const { return MovementDirection == EALSMovementDirection::Forward; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsMovingRight() const { return MovementDirection == EALSMovementDirection::Right; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsMovingLeft() const { return MovementDirection == EALSMovementDirection::Left; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsMovementActionNone() const { return MovementAction == EALSMovementAction::None; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsOverlayState(EALSOverlayState InState) {
        return OverlayState == InState;
    }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsNotOverlayState(EALSOverlayState InState) {
        return OverlayState != InState;
    }

    //// Anim notify

    /// Additive Transitions

    /* Stop Transition/Turn Animations */

    UFUNCTION()
    protected void AnimNotify_StopTransition() {
        StopSlotAnimation(0.2, NAME_Grounded___Slot);
        StopSlotAnimation(0.2, NAME__TransitionSlot_N_TurnRotate);
        StopSlotAnimation(0.2, NAME__TransitionSlot_CLF_TurnRotate);
    }


    /* Set / Reset Grounded Entry State */
    UFUNCTION()
    protected void AnimNotify_Reset_GroundedEntryState() {
        SetGroundedEntryState(EALSGroundedEntryState::None);
    }

    /// Cycle Blending Notify Events

    /* Pivot */
    UFUNCTION()
    protected void AnimNotify_Pivot() {
        OnPivot();
    }

    /* Set Tracked Hips Direction F */
    UFUNCTION()
    protected void AnimNotify_Hips_F() {
        SetTrackedHipsDirection(EALSHipsDirection::F);
    }

    /* Set Tracked Hips Direction B */
    UFUNCTION()
    protected void AnimNotify_Hips_B() {
        SetTrackedHipsDirection(EALSHipsDirection::B);
    }

    /* Set Tracked Hips Direction LF */
    UFUNCTION()
    protected void AnimNotify_Hips_LF() {
        SetTrackedHipsDirection(EALSHipsDirection::LF);
    }

    /* Set Tracked Hips Direction LB */
    UFUNCTION()
    protected void AnimNotify_Hips_LB() {
        SetTrackedHipsDirection(EALSHipsDirection::LB);
    }

    /* Set Tracked Hips Direction RF */
    UFUNCTION()
    protected void AnimNotify_Hips_RF() {
        SetTrackedHipsDirection(EALSHipsDirection::RF);
    }

    /* Set Tracked Hips Direction RB */
    UFUNCTION()
    protected void AnimNotify_Hips_RB() {
        SetTrackedHipsDirection(EALSHipsDirection::RB);
    }

    /// Anim Notify Transition Events

    // Stopping Transitions

    /* ->N Stop R */
    UFUNCTION()
    protected void AnimNotify_N_Stop_R() {
        FALSDynamicMontageParams P;
        P.Animation = NStopR;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.4;

        PlayTransition(P);
    }

    /* ->N Stop L */
    UFUNCTION()
    protected void AnimNotify_N_Stop_L() {
        FALSDynamicMontageParams P;
        P.Animation = NStopL;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.4;

        PlayTransition(P);
    }

    /* ->CLF Stop */
    UFUNCTION()
    protected void AnimNotify_CLF_Stop() {
        FALSDynamicMontageParams P;
        P.Animation = CLF_Stop;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.2;

        PlayTransition(P);
    }

    /* ->N QuickStop */
    UFUNCTION()
    protected void AnimNotify_N_QuickStop() {
        FALSDynamicMontageParams P;
        P.Animation = N_QuickStop;
        P.BlendInTime = 0.1;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.75;
        P.StartTime = 0.3;

        PlayTransition(P);
    }

    // Movement State / Action Transitions

    /* Roll->Idle */
    UFUNCTION()
    protected void AnimNotify_Roll_To_Idle() {
        FALSDynamicMontageParams P;
        P.Animation = Roll_To_Idle;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.2;

        PlayTransition(P);
    }

    /* Land->Idle */
    UFUNCTION()
    protected void AnimNotify_Land_To_Idle() {
        FALSDynamicMontageParams P;
        P.Animation = Land_To_Idle;
        P.BlendInTime = 0.1;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.4;
        P.StartTime = 0;

        PlayTransition(P);
    }

    // Overlay State Transitions

    /* Bow transition Relaxed->Ready */
    UFUNCTION()
    protected void AnimNotify_Bow_Relaxed_To_Ready() {
        FALSDynamicMontageParams P;
        P.Animation = Bow_Relaxed_To_Ready;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.3;

        PlayTransitionChecked(P);
    }

    /* Bow transition Ready->Relaxed */
    UFUNCTION()
    protected void AnimNotify_Bow_Ready_To_Relaxed() {
        FALSDynamicMontageParams P;
        P.Animation = Bow_Ready_To_Relaxed;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.3;

        PlayTransitionChecked(P);
    }

    /* M4A1 Transition Relaxed->Ready */
    UFUNCTION()
    protected void AnimNotify_M4A1_Relaxed_To_Ready() {
        FALSDynamicMontageParams P;
        P.Animation = M4A1_Relaxed_To_Ready;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.75;
        P.StartTime = 0.3;

        PlayTransitionChecked(P);
    }

    /* M4A1 Transition Ready->Relaxed */
    UFUNCTION()
    protected void AnimNotify_M4A1_Ready_To_Relaxed() {
        FALSDynamicMontageParams P;
        P.Animation = M4A1_Ready_To_Relaxed;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.3;

        PlayTransitionChecked(P);
    }

    /* Pistol 1H Transition Relaxed->Ready */
    UFUNCTION()
    protected void AnimNotify_Pistol_1H_Relaxed_To_Ready() {
        FALSDynamicMontageParams P;
        P.Animation = Pistol_1H_Relaxed_To_Ready;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.75;
        P.StartTime = 0.3;

        PlayTransitionChecked(P);
    }

    /* Pistol 1H Transition Ready->Relaxed */
    UFUNCTION()
    protected void AnimNotify_Pistol_1H_Ready_To_Relaxed() {
        FALSDynamicMontageParams P;
        P.Animation = Pistol_1H_Ready_To_Relaxed;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.3;

        PlayTransitionChecked(P);
    }

    /* Pistol 2H Transition Relaxed->Ready */
    UFUNCTION()
    protected void AnimNotify_Pistol_2H_Relaxed_To_Ready() {
        FALSDynamicMontageParams P;
        P.Animation = Pistol_2H_Relaxed_To_Ready;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.75;
        P.StartTime = 0.3;

        PlayTransitionChecked(P);
    }

    /* Pistol 2H Transition Ready->Relaxed */
    UFUNCTION()
    protected void AnimNotify_Pistol_2H_Ready_To_Relaxed() {
        FALSDynamicMontageParams P;
        P.Animation = Pistol_2H_Ready_To_Relaxed;
        P.BlendInTime = 0.2;
        P.BlendOutTime = 0.2;
        P.PlayRate = 1.5;
        P.StartTime = 0.3;

        PlayTransitionChecked(P);
    }
}
