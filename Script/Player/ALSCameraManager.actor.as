event void FEvent_ViewModeChange(EALSViewMode NewViewMode, EALSViewMode OldViewMode);

UCLASS(Abstract)
// TODO: rename
class AALSCameraManagerAS : APlayerCameraManager {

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

    // ---------------- Properties ------------------------

    UPROPERTY(DefaultComponent, VisibleAnywhere, BlueprintReadWrite, Category = "ALS|Camera")
    USkeletalMeshComponent CameraBehavior;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Camera")
    protected FRotator DebugViewRotation = FRotator(-5, 180, 0);

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Camera")
    protected FVector DebugViewOffset = FVector(350, 0, 50);

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Camera")
    protected float ThirdPersonFOV = 90.0;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Camera")
    protected float FirstPersonFOV = 90.0;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Camera")
    protected float LookUpDownRate = 1.25f;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Camera")
    protected float LookLeftRightRate = 1.25f;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Camera")
    protected bool bRightShoulder = true;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Camera")
    EALSViewMode ViewMode = EALSViewMode::ThirdPerson;

    // ---------------- Variables ------------------------

    FEvent_ViewModeChange ViewModeChangeEvent;

    protected FVector RootLocation;
    protected FTransform SmoothedPivotTarget;
    protected FVector PivotLocation;
    protected FVector TargetCameraLocation;
    protected FRotator TargetCameraRotation;

    private ACharacter ControlledCharacter;
    private UALSPlayerCameraBehaviorAS CameraBehaviorAnim;
    private UDebugComponent ALSDebugComponent;

    private float LastDeltaSecods = 0;

    // ---------------- Defaults ------------------------

    default CameraBehavior.bHiddenInGame = true;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    void Tick(float DeltaSeconds) { //
        LastDeltaSecods = DeltaSeconds;
    }

    void OnPossess(ATempBaseCharacter NewCharacter) {
        // Set "Controlled Pawn" when Player Controller Possesses new character. (called from Player Controller)
        check(NewCharacter.isValid(), "NewCharacter invalid");

        ControlledCharacter = NewCharacter;
        ALSDebugComponent = UDebugComponent::Get(NewCharacter);

        // Update references in the Camera Behavior AnimBP.
        CameraBehaviorAnim = Cast<UALSPlayerCameraBehaviorAS>(CameraBehavior.GetAnimInstance());
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.MovementState = NewCharacter.LocomotionSystemComp.GetMovementState();
            CameraBehaviorAnim.MovementAction = NewCharacter.LocomotionSystemComp.GetMovementAction();
            CameraBehaviorAnim.bRightShoulder = bRightShoulder;
            CameraBehaviorAnim.Gait = NewCharacter.LocomotionSystemComp.GetGait();
            CameraBehaviorAnim.SetRotationMode(NewCharacter.LocomotionSystemComp.GetRotationMode());
            CameraBehaviorAnim.Stance = NewCharacter.LocomotionSystemComp.GetStance();
            CameraBehaviorAnim.ViewMode = ViewMode;
        }

        // Initial position
        const FVector TPSLoc = GetThirdPersonPivotTarget().GetLocation();
        SetActorLocation(TPSLoc);
        SmoothedPivotTarget.SetLocation(TPSLoc);
    }

    private float GetCameraBehaviorParam(FName CurveName) const {
        if (CameraBehaviorAnim.isNotValid())
            return 0;

        return CameraBehaviorAnim.GetCurveValue(CurveName);
    }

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

    UFUNCTION(BlueprintOverride)
    protected bool BlueprintUpdateCamera(AActor CameraTarget, FVector& NewCameraLocation, FRotator& NewCameraRotation, float32& NewCameraFOV) {
        if (ControlledCharacter.isNotValid())
            return false;

        // Step 1: Get Camera Parameters from CharacterBP via the Camera Interface
        const FTransform PivotTarget = GetThirdPersonPivotTarget();
        const FVector FPTarget = GetFirstPersonCameraTarget();

        // Step 2: Calculate Target Camera Rotation. Use the Control Rotation and interpolate for smooth camera rotation.
        const FRotator InterpResult = KismetMath::RInterpTo(GetCameraRotation(), GetOwningPlayerController().ControlRotation, LastDeltaSecods, GetCameraBehaviorParam(NAME_RotationLagSpeed));

        TargetCameraRotation = KismetMath::Lerp(InterpResult, DebugViewRotation, GetCameraBehaviorParam(NAME_Override_Debug), true);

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
        float TraceRadius;
        // TODO: test
        ECollisionChannel TraceChannel = GetThirdPersonTraceParams(TraceOrigin, TraceRadius);

        TArray<AActor> ActorsToIgnore;
        ActorsToIgnore.Add(this);
        ActorsToIgnore.Add(CameraTarget);

        FHitResult HitResult;
        const bool bHit = System::SphereTraceSingle(TraceOrigin,
                                                    TargetCameraLocation,
                                                    TraceRadius, // TODO test
                                                    UCollisionProfile::ConvertToTraceType(TraceChannel),
                                                    false,
                                                    ActorsToIgnore,
                                                    EDrawDebugTrace::None,
                                                    HitResult,
                                                    true);

        if (ALSDebugComponent.isValid() && ALSDebugComponent.bShowTraces) {
            const FCollisionShape SphereCollisionShape = FCollisionShape::MakeSphere(TraceRadius);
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

        const FTransform MixedTransform = KismetMath::TLerp(TargetCameraTransform, FPTargetCameraTransform, GetCameraBehaviorParam(NAME_Weight_FirstPerson));

        const FTransform TargetTransform = KismetMath::TLerp(MixedTransform, FTransform(DebugViewRotation, TargetCameraLocation, FVector::OneVector), GetCameraBehaviorParam(NAME_Override_Debug));

        NewCameraLocation = TargetTransform.Location;
        NewCameraRotation = TargetTransform.Rotator();
        NewCameraFOV = Math::Lerp(ThirdPersonFOV, FirstPersonFOV, GetCameraBehaviorParam(NAME_Weight_FirstPerson));

        return true;
    }

    void CameraUpAction(float Value) { GetOwningPlayerController().AddPitchInput(LookUpDownRate * Value); }
    void CameraRightAction(float Value) { GetOwningPlayerController().AddYawInput(LookLeftRightRate * Value); }
    void CameraTapAction() {
        if (ViewMode == EALSViewMode::FirstPerson) {
            // Don't swap shoulders on first person mode
            return;
        }
        // Switch shoulders
        SetRightShoulder(!bRightShoulder);
    }

    void CameraHeldAction() {
        // Switch camera mode
        if (ViewMode == EALSViewMode::FirstPerson) {
            SetViewMode(EALSViewMode::ThirdPerson);

        } else if (ViewMode == EALSViewMode::ThirdPerson) {
            SetViewMode(EALSViewMode::FirstPerson);
        }
    }

    void OnMovementStateChanged(EALSMovementState NewState) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.MovementState = NewState;
        }
    }

    void OnMovementActionChanged(EALSMovementAction NewAction) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.MovementAction = NewAction;
        }
    }

    void OnStanceChanged(EALSStance NewStance) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.Stance = NewStance;
        }
    }

    void OnRotationModeChanged(EALSRotationMode NewRotationMode) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.SetRotationMode(NewRotationMode);
        }
    }

    void OnGaitChanged(EALSGait NewGait) {
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.Gait = NewGait;
        }
    }

    void SetViewMode(EALSViewMode NewViewMode, bool bForce = false) {
        if (bForce || ViewMode != NewViewMode) {
            const EALSViewMode Prev = ViewMode;
            ViewMode = NewViewMode;
            ViewModeChangeEvent.Broadcast(NewViewMode, Prev);

            if (CameraBehaviorAnim.isValid()) {
                CameraBehaviorAnim.ViewMode = NewViewMode;
            }
        }
    }

    void SetRightShoulder(bool bNewRightShoulder) {
        bRightShoulder = bNewRightShoulder;
        if (CameraBehaviorAnim.isValid()) {
            CameraBehaviorAnim.bRightShoulder = bRightShoulder;
        }
    }

    private ECollisionChannel GetThirdPersonTraceParams(FVector& TraceOrigin, float& TraceRadius) {
        const FName CameraSocketName = bRightShoulder ? n"TP_CameraTrace_R" : n"TP_CameraTrace_L";
        TraceOrigin = ControlledCharacter.Mesh.GetSocketLocation(CameraSocketName);
        TraceRadius = 15.0f; // TODO: magic num

        return ECollisionChannel::ECC_Camera;
    }

    FTransform GetThirdPersonPivotTarget() {
        return FTransform(InRotation = ControlledCharacter.GetActorRotation(),
                          InTranslation = (ControlledCharacter.Mesh.GetSocketLocation(n"Head") + ControlledCharacter.Mesh.GetSocketLocation(n"root")) / 2.0,
                          InScale3D = FVector::OneVector);
    }

    private FVector GetFirstPersonCameraTarget() { return ControlledCharacter.Mesh.GetSocketLocation(NAME_FP_Camera); }
}
