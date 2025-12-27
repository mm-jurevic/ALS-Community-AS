UCLASS(Abstract)
class AALSCameraManagerAS : APlayerCameraManager {

    // ---------------- Properties ------------------------

    UPROPERTY(DefaultComponent, VisibleAnywhere, BlueprintReadWrite, Category = "ALS|Camera")
    USkeletalMeshComponent CameraBehavior;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "ALS|Camera")
    protected FVector RootLocation;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "ALS|Camera")
    protected FTransform SmoothedPivotTarget;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "ALS|Camera")
    protected FVector PivotLocation;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "ALS|Camera")
    protected FVector TargetCameraLocation;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "ALS|Camera")
    protected FRotator TargetCameraRotation;

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Camera")
    protected FRotator DebugViewRotation;

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Camera")
    protected FVector DebugViewOffset;

    // ---------------- Variables ------------------------

    UPROPERTY(VisibleAnywhere, BlueprintReadWrite, Category = "ALS|Camera")
    ATempBaseCharacter ControlledCharacter = nullptr;

    UPROPERTY(NotVisible)
    private UDebugComponent ALSDebugComponent = nullptr;

    private FName NAME_CameraOffset_X = n"CameraOffset_X";
    private FName NAME_CameraOffset_Y = n"CameraOffset_Y";
    private FName NAME_CameraOffset_Z = n"CameraOffset_Z";
    private FName NAME_PivotOffset_X = n"PivotOffset_X";
    private FName NAME_PivotOffset_Y = n"PivotOffset_Y";
    private FName NAME_PivotOffset_Z = n"PivotOffset_Z";
    private FName NAME_PivotLagSpeed_X = n"PivotLagSpeed_X";
    private FName NAME_PivotLagSpeed_Y = n"PivotLagSpeed_Y";
    private FName NAME_PivotLagSpeed_Z = n"PivotLagSpeed_Z";
    private FName NAME_RotationLagSpeed = n"RotationLagSpeed";
    private FName NAME_Weight_FirstPerson = n"Weight_FirstPerson";
    private FName NAME_Override_Debug = n"Override_Debug";

    private float LastDeltaSecods = 0;

    // ---------------- Defaults ------------------------

    default CameraBehavior.bHiddenInGame = true;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    void Tick(float DeltaSeconds) {
        LastDeltaSecods = DeltaSeconds;
    }

    void OnPossess(ATempBaseCharacter NewCharacter) {
        // Set "Controlled Pawn" when Player Controller Possesses new character. (called from Player Controller)
        check(NewCharacter.isValid(), "newCharacter invalid");
        ControlledCharacter = NewCharacter;

        // Update references in the Camera Behavior AnimBP.
        auto ALSBehavior = Cast<UALSPlayerCameraBehaviorAS>(CameraBehavior.GetAnimInstance());
        if (ALSBehavior.isValid()) {
            NewCharacter.SetCameraBehavior(ALSBehavior);
            ALSBehavior.MovementState = NewCharacter.GetMovementState();
            ALSBehavior.MovementAction = NewCharacter.GetMovementAction();
            ALSBehavior.bRightShoulder = NewCharacter.IsRightShoulder();
            ALSBehavior.Gait = NewCharacter.GetGait();
            ALSBehavior.SetRotationMode(NewCharacter.GetRotationMode());
            ALSBehavior.Stance = NewCharacter.GetStance();
            ALSBehavior.ViewMode = NewCharacter.GetViewMode();
        }

        // Initial position
        const FVector TPSLoc = ControlledCharacter.GetThirdPersonPivotTarget().GetLocation();
        SetActorLocation(TPSLoc);
        SmoothedPivotTarget.SetLocation(TPSLoc);

        ALSDebugComponent = UDebugComponent::Get(ControlledCharacter);
    }

    float GetCameraBehaviorParam(FName curveName) const {
        UAnimInstance Inst = CameraBehavior.GetAnimInstance();

        if (Inst.isNotValid())
            return 0;

        return Inst.GetCurveValue(curveName);
    }

    void DrawDebugTargets(FVector pivotTargetLocation) {
        if (!System::IsDedicatedServer()) {
            System::DrawDebugSphere(pivotTargetLocation, 16, 8, FLinearColor::Green, 0, 0.5);
            System::DrawDebugSphere(SmoothedPivotTarget.Location, 16, 8, FLinearColor(1, 0.167, 0, 1), 0, 0.5);
            System::DrawDebugSphere(PivotLocation, 16, 8, FLinearColor(0, 0.667, 1, 1), 0, 0.5);
            System::DrawDebugLine(SmoothedPivotTarget.Location, pivotTargetLocation, FLinearColor(1, 0.167, 0, 1), 0, 1);
            System::DrawDebugLine(PivotLocation, SmoothedPivotTarget.Location, FLinearColor(0, 0.667, 1, 1), 0, 1);
        }
    }

    UFUNCTION(BlueprintOverride)
    protected bool BlueprintUpdateCamera(AActor CameraTarget, FVector& NewCameraLocation, FRotator& NewCameraRotation, float32& NewCameraFOV) {
        if (!CameraTarget.IsA(ATempBaseCharacter) || ControlledCharacter.isNotValid())
            return false;

        // Step 1: Get Camera Parameters from CharacterBP via the Camera Interface
        const FTransform pivotTarget = ControlledCharacter.GetThirdPersonPivotTarget();
        const FVector FPTarget = ControlledCharacter.GetFirstPersonCameraTarget();
        float TPFOV = 90.0;
        float FPFOV = 90.0;
        bool bRightShoulder = false;
        // TODO: test
        ControlledCharacter.GetCameraParameters(TPFOV, FPFOV, bRightShoulder);

        // Step 2: Calculate Target Camera Rotation. Use the Control Rotation and interpolate for smooth camera rotation.
        const FRotator InterpResult = KismetMath::RInterpTo(GetCameraRotation(), GetOwningPlayerController().ControlRotation, LastDeltaSecods, GetCameraBehaviorParam(NAME_RotationLagSpeed));

        TargetCameraRotation = KismetMath::Lerp(InterpResult, DebugViewRotation, GetCameraBehaviorParam(NAME_Override_Debug), true);

        // Step 3: Calculate the Smoothed Pivot Target (Orange Sphere).
        // Get the 3P Pivot Target (Green Sphere) and interpolate using axis independent lag for maximum control.
        const FVector LagSpd(GetCameraBehaviorParam(NAME_PivotLagSpeed_X), GetCameraBehaviorParam(NAME_PivotLagSpeed_Y), GetCameraBehaviorParam(NAME_PivotLagSpeed_Z));

        const FVector AxisIndpLag = CameraMgrUtils::CalculateAxisIndependentLag(SmoothedPivotTarget.Location, pivotTarget.Location, TargetCameraRotation, LagSpd, LastDeltaSecods);

        SmoothedPivotTarget.Rotation = pivotTarget.Rotation;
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
                       pivotTarget.Location + DebugViewOffset,
                       GetCameraBehaviorParam(NAME_Override_Debug));

        // Step 6: Trace for an object between the camera and character to apply a corrective offset.
        // Trace origins are set within the Character BP via the Camera Interface.
        // Functions like the normal spring arm, but can allow for different trace origins regardless of the pivot
        FVector TraceOrigin;
        float TraceRadius;
        // TODO: test
        ECollisionChannel TraceChannel = ControlledCharacter.GetThirdPersonTraceParams(TraceOrigin, TraceRadius);

        TArray<AActor> ActorsToIgnore;
        ActorsToIgnore.Add(this);
        ActorsToIgnore.Add(ControlledCharacter);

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
        NewCameraFOV = Math::Lerp(TPFOV, FPFOV, GetCameraBehaviorParam(NAME_Weight_FirstPerson));

        return true;
    }
}
