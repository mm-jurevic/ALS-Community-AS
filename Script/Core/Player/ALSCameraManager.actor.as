event void FEvent_ViewModeChange(EALSViewMode NewViewMode, EALSViewMode OldViewMode);

UCLASS(Abstract)
class AALSCameraManager : APlayerCameraManager {

    access Internal = private, AALSPlayerController, ULocomotionSystemComponent;

    private const FName NAME_FP_Camera("FP_Camera");
    private const FName NAME_CameraOffset_X = n"CameraOffset_X";
    private const FName NAME_CameraOffset_Y = n"CameraOffset_Y";
    private const FName NAME_CameraOffset_Z = n"CameraOffset_Z";
    private const FName NAME_PivotOffset_X = n"PivotOffset_X";
    private const FName NAME_PivotOffset_Y = n"PivotOffset_Y";
    private const FName NAME_PivotOffset_Z = n"PivotOffset_Z";
    private const FName NAME_PivotLagSpeed_X = n"PivotLagSpeed_X";
    private const FName NAME_PivotLagSpeed_Y = n"PivotLagSpeed_Y";
    private const FName NAME_PivotLagSpeed_Z = n"PivotLagSpeed_Z";
    private const FName NAME_RotationLagSpeed = n"RotationLagSpeed";
    private const FName NAME_Weight_FirstPerson = n"Weight_FirstPerson";
    private const FName NAME_Override_Debug = n"Override_Debug";

    FEvent_ViewModeChange ViewModeChangeEvent;

    default CameraBehavior.bHiddenInGame = true;

    // ---------------- Properties ------------------------

    UPROPERTY(DefaultComponent, VisibleAnywhere, BlueprintReadWrite, Category = "ALS")
    USkeletalMeshComponent CameraBehavior;

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    protected FRotator DebugViewRotation = FRotator(-5, 180, 0);

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    protected FVector DebugViewOffset = FVector(350, 0, 50);

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    protected float ThirdPersonFOV = 90;

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    protected float FirstPersonFOV = 90;

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    protected float LookUpDownRate = 1.25;

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    protected float LookLeftRightRate = 1.25;

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    protected bool bRightShoulder = true;

    UPROPERTY(EditDefaultsOnly, Category = "ALS")
    access:Internal EALSViewMode ViewMode = EALSViewMode::ThirdPerson;

    UPROPERTY(EditDefaultsOnly, Category = "ALS", meta = (EditCondition = "ViewMode == EALSViewMode::ThirdPerson", EditConditionHides))
    protected float ThirdPersonTraceRadius = 15;

    // ---------------- Variables ------------------------

    protected FVector RootLocation;
    protected FTransform SmoothedPivotTarget;
    protected FVector PivotLocation;
    protected FVector TargetCameraLocation;
    protected FRotator TargetCameraRotation;

    private ACharacter ControlledCharacter;
    private UALSPlayerCameraBehavior CameraBehaviorAnim;
    private ULocomotionSystemComponent LocomotionComponent;
    private UDebugComponent DebugComponent;

    private float LastDeltaSecods = 0;

    // ---------------- Functions ------------------------

    access:Internal void OnPossess(ACharacter NewCharacter) {
        // Set "Controlled Pawn" when Player Controller Possesses new character. (called from Player Controller)
        check(NewCharacter.isValid(), "NewCharacter invalid");

        ControlledCharacter = NewCharacter;
        LocomotionComponent = ULocomotionSystemComponent::Get(NewCharacter);
        DebugComponent = UDebugComponent::Get(NewCharacter);

        // Update references in the Camera Behavior AnimBP.
        CameraBehaviorAnim = Cast<UALSPlayerCameraBehavior>(CameraBehavior.GetAnimInstance());
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.MovementState = LocomotionComponent.GetMovementState();
            CameraBehaviorAnim.MovementAction = LocomotionComponent.GetMovementAction();
            CameraBehaviorAnim.bRightShoulder = bRightShoulder;
            CameraBehaviorAnim.Gait = LocomotionComponent.GetGait();
            CameraBehaviorAnim.SetRotationMode(LocomotionComponent.GetRotationMode());
            CameraBehaviorAnim.Stance = LocomotionComponent.GetStance();
            CameraBehaviorAnim.ViewMode = ViewMode;
        }

        // Initial position
        const FVector TPSLoc = GetThirdPersonPivotTarget().GetLocation();
        SetActorLocation(TPSLoc);
        SmoothedPivotTarget.SetLocation(TPSLoc);
    }

    UFUNCTION(BlueprintOverride)
    protected void Tick(float DeltaSeconds) { //
        LastDeltaSecods = DeltaSeconds;
    }

    UFUNCTION(BlueprintOverride)
    protected bool BlueprintUpdateCamera(AActor CameraTarget, FVector& NewCameraLocation, FRotator& NewCameraRotation, float32& NewCameraFOV) {
        if (ControlledCharacter.isNotValid())
            return false;

        // Step 1: Get Camera Parameters from CharacterBP via the Camera Interface
        const FTransform PivotTarget = GetThirdPersonPivotTarget();
        const FVector FPTarget = GetFirstPersonCameraTarget();

        // Step 2: Calculate Target Camera Rotation. Use the Control Rotation and interpolate for smooth camera rotation.
        const FRotator InterpResult = Math::RInterpTo(GetCameraRotation(), GetOwningPlayerController().ControlRotation, LastDeltaSecods, GetCameraBehaviorParam(NAME_RotationLagSpeed));

        TargetCameraRotation = Math::LerpShortestPath(InterpResult, DebugViewRotation, GetCameraBehaviorParam(NAME_Override_Debug));

        // Step 3: Calculate the Smoothed Pivot Target (Orange Sphere).
        // Get the 3P Pivot Target (Green Sphere) and interpolate using axis independent lag for maximum control.
        const FVector LagSpd(GetCameraBehaviorParam(NAME_PivotLagSpeed_X), GetCameraBehaviorParam(NAME_PivotLagSpeed_Y), GetCameraBehaviorParam(NAME_PivotLagSpeed_Z));

        const FVector AxisIndpLag = CameraMgrUtils::CalculateAxisIndependentLag(SmoothedPivotTarget.Location, PivotTarget.Location, TargetCameraRotation, LagSpd, LastDeltaSecods);

        SmoothedPivotTarget.Rotation = PivotTarget.Rotation;
        SmoothedPivotTarget.Location = AxisIndpLag;
        SmoothedPivotTarget.Scale3D = FVector::OneVector;

        // Step 4: Calculate Pivot Location (BlueSphere). Get the Smoothed
        // Pivot Target and apply local offsets for further camera control.
        PivotLocation = SmoothedPivotTarget.Location + SmoothedPivotTarget.Rotator().GetForwardVector() * GetCameraBehaviorParam(NAME_PivotOffset_X) +
            SmoothedPivotTarget.Rotator().GetRightVector() * GetCameraBehaviorParam(NAME_PivotOffset_Y) + SmoothedPivotTarget.Rotator().GetUpVector() * GetCameraBehaviorParam(NAME_PivotOffset_Z);

        // Step 5: Calculate Target Camera Location. Get the Pivot location and apply camera relative offsets.
        TargetCameraLocation =
            Math::Lerp(PivotLocation + TargetCameraRotation.GetForwardVector() * GetCameraBehaviorParam(NAME_CameraOffset_X) +
                           TargetCameraRotation.GetRightVector() * GetCameraBehaviorParam(NAME_CameraOffset_Y) + TargetCameraRotation.GetUpVector() * GetCameraBehaviorParam(NAME_CameraOffset_Z),
                       PivotTarget.Location + DebugViewOffset,
                       GetCameraBehaviorParam(NAME_Override_Debug));

        // Step 6: Trace for an object between the camera and character to apply a corrective offset.
        // Trace origins are set within the Character BP via the Camera Interface.
        // Functions like the normal spring arm, but can allow for different trace origins regardless of the pivot
        FVector TraceOrigin;
        ECollisionChannel TraceChannel = GetThirdPersonTraceParams(TraceOrigin);

        TArray<AActor> ActorsToIgnore;
        ActorsToIgnore.Add(this);
        ActorsToIgnore.Add(CameraTarget);

        FHitResult HitResult;
        const bool bHit = System::SphereTraceSingle(TraceOrigin,
                                                    TargetCameraLocation,
                                                    ThirdPersonTraceRadius,
                                                    UCollisionProfile::ConvertToTraceType(TraceChannel),
                                                    false,
                                                    ActorsToIgnore,
                                                    EDrawDebugTrace::None,
                                                    HitResult,
                                                    true);

        if (DebugComponent.isValid() && DebugComponent.bShowTraces) {
            const FCollisionShape SphereCollisionShape = FCollisionShape::MakeSphere(ThirdPersonTraceRadius);
            DebugUtils::DrawDebugSphereTraceSingle(TraceOrigin,
                                                   TargetCameraLocation,
                                                   SphereCollisionShape,
                                                   EDrawDebugTrace::ForOneFrame,
                                                   bHit,
                                                   HitResult,
                                                   FLinearColor::Red,
                                                   FLinearColor::Green,
                                                   5.0f);
        }

        if (HitResult.isValidBlockingHit()) {
            TargetCameraLocation += HitResult.Location - HitResult.TraceEnd;
        }

        // Step 8: Lerp First Person Override and return target camera parameters.
        FTransform TargetCameraTransform(TargetCameraRotation, TargetCameraLocation, FVector::OneVector);
        FTransform FPTargetCameraTransform(TargetCameraRotation, FPTarget, FVector::OneVector);

        FTransform MixedTransform;
        MixedTransform.Blend( //
            TargetCameraTransform,
            FPTargetCameraTransform,
            GetCameraBehaviorParam(NAME_Weight_FirstPerson));

        FTransform TargetTransform;
        TargetTransform.Blend( //
            MixedTransform,
            FTransform(DebugViewRotation, TargetCameraLocation, FVector::OneVector),
            GetCameraBehaviorParam(NAME_Override_Debug));

        NewCameraLocation = TargetTransform.Location;
        NewCameraRotation = TargetTransform.Rotator();
        NewCameraFOV = Math::Lerp(ThirdPersonFOV, FirstPersonFOV, GetCameraBehaviorParam(NAME_Weight_FirstPerson));

        return true;
    }

    /* Actions */

    access:Internal void CameraUpAction(float Value) { GetOwningPlayerController().AddPitchInput(LookUpDownRate * Value); }
    access:Internal void CameraRightAction(float Value) { GetOwningPlayerController().AddYawInput(LookLeftRightRate * Value); }
    access:Internal void CameraTapAction() {
        if (ViewMode == EALSViewMode::FirstPerson) {
            // Don't swap shoulders on first person mode
            return;
        }
        // Switch shoulders
        bRightShoulder = !bRightShoulder;
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.bRightShoulder = bRightShoulder;
        }
    }

    access:Internal void CameraHeldAction() {
        // Switch camera mode
        if (ViewMode == EALSViewMode::FirstPerson) {
            SetViewMode(EALSViewMode::ThirdPerson);

        } else if (ViewMode == EALSViewMode::ThirdPerson) {
            SetViewMode(EALSViewMode::FirstPerson);
        }
    }

    /* Callbacks */

    access:Internal void OnMovementStateChanged(EALSMovementState NewState) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.MovementState = NewState;
        }
    }

    access:Internal void OnMovementActionChanged(EALSMovementAction NewAction) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.MovementAction = NewAction;
        }
    }

    access:Internal void OnStanceChanged(EALSStance NewStance) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.Stance = NewStance;
        }
    }

    access:Internal void OnRotationModeChanged(EALSRotationMode NewRotationMode) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.SetRotationMode(NewRotationMode);
        }
    }

    access:Internal void OnGaitChanged(EALSGait NewGait) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.Gait = NewGait;
        }
    }

    access:Internal void SetViewMode(EALSViewMode NewViewMode, bool bForce = false) {
        if (bForce || ViewMode != NewViewMode) {
            const EALSViewMode Prev = ViewMode;
            ViewMode = NewViewMode;
            ViewModeChangeEvent.Broadcast(NewViewMode, Prev);

            if (CameraBehaviorAnim.isValid()) {
                CameraBehaviorAnim.ViewMode = NewViewMode;
            }
        }
    }

    /* Getters & Setters */

    void DrawDebugTargets() {
        if (!System::IsDedicatedServer()) {
            FVector PivotTargetLocation = GetThirdPersonPivotTarget().GetLocation();
            System::DrawDebugSphere(PivotTargetLocation, 16, 8, FLinearColor::Green, 0, 0.5);
            System::DrawDebugSphere(SmoothedPivotTarget.Location, 16, 8, FLinearColor(1, 0.167, 0, 1), 0, 0.5);
            System::DrawDebugSphere(PivotLocation, 16, 8, FLinearColor(0, 0.667, 1, 1), 0, 0.5);
            System::DrawDebugLine(SmoothedPivotTarget.Location, PivotTargetLocation, FLinearColor(1, 0.167, 0, 1), 0, 1);
            System::DrawDebugLine(PivotLocation, SmoothedPivotTarget.Location, FLinearColor(0, 0.667, 1, 1), 0, 1);
        }
    }

    float GetCameraBehaviorParam(FName CurveName) const {
        if (CameraBehaviorAnim.isNotValid())
            return 0;

        return CameraBehaviorAnim.GetCurveValue(CurveName);
    }

    ECollisionChannel GetThirdPersonTraceParams(FVector& TraceOrigin) const {
        const FName CameraSocketName = bRightShoulder ? n"TP_CameraTrace_R" : n"TP_CameraTrace_L";
        TraceOrigin = ControlledCharacter.Mesh.GetSocketLocation(CameraSocketName);

        return ECollisionChannel::ECC_Camera;
    }

    FTransform GetThirdPersonPivotTarget() const {
        return FTransform(InRotation = ControlledCharacter.GetActorRotation(),
                          InTranslation = (ControlledCharacter.Mesh.GetSocketLocation(n"Head") + ControlledCharacter.Mesh.GetSocketLocation(n"root")) / 2.0,
                          InScale3D = FVector::OneVector);
    }

    FVector GetFirstPersonCameraTarget() const { return ControlledCharacter.Mesh.GetSocketLocation(NAME_FP_Camera); }
}
