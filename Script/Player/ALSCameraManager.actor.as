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
    AALSBaseCharacter ControlledCharacter = nullptr;

    UPROPERTY(NotVisible)
    private UALSDebugComponent ALSDebugComponent = nullptr;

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

    // ---------------- Defaults ------------------------

    default CameraBehavior.bHiddenInGame = true;

    // ---------------- Functions ------------------------

    void OnPossess(AALSBaseCharacter newCharacter) {
        // Set "Controlled Pawn" when Player Controller Possesses new character. (called from Player Controller)
        check(newCharacter.isValid(), "newCharacter invalid");
        ControlledCharacter = newCharacter;

        // Update references in the Camera Behavior AnimBP.
        auto alsBehavior = Cast<UALSPlayerCameraBehaviorAS>(CameraBehavior.GetAnimInstance());
        if (alsBehavior.isValid()) {
            // TODO
            // newCharacter.SetCameraBehavior(alsBehavior);
            alsBehavior.MovementState = newCharacter.GetMovementState();
            alsBehavior.MovementAction = newCharacter.GetMovementAction();
            alsBehavior.bRightShoulder = newCharacter.IsRightShoulder();
            alsBehavior.Gait = newCharacter.GetGait();
            alsBehavior.SetRotationMode(newCharacter.GetRotationMode());
            alsBehavior.Stance = newCharacter.GetStance();
            alsBehavior.ViewMode = newCharacter.GetViewMode();
        }

        // Initial position
        const FVector TPSLoc = ControlledCharacter.GetThirdPersonPivotTarget().GetLocation();
        SetActorLocation(TPSLoc);
        SmoothedPivotTarget.SetLocation(TPSLoc);

        ALSDebugComponent = UALSDebugComponent::Get(ControlledCharacter);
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
    protected bool BlueprintUpdateCamera(AActor cameraTarget, float deltaTime, FVector& newCameraLocation, FRotator& newCameraRotation, float32& newCameraFOV) {
        if (!cameraTarget.IsA(AALSBaseCharacter) || ControlledCharacter.isNotValid())
            return false;

        // Step 1: Get Camera Parameters from CharacterBP via the Camera Interface
        const FTransform pivotTarget = ControlledCharacter.GetThirdPersonPivotTarget();
        const FVector FPTarget = ControlledCharacter.GetFirstPersonCameraTarget();
        float32 TPFOV = 90.0f;
        float32 FPFOV = 90.0f;
        bool bRightShoulder = false;
        // TODO: test
        ControlledCharacter.GetCameraParameters(TPFOV, FPFOV, bRightShoulder);

        // Step 2: Calculate Target Camera Rotation. Use the Control Rotation and interpolate for smooth camera rotation.
        const FRotator interpResult = KismetMath::RInterpTo(GetCameraRotation(), GetOwningPlayerController().ControlRotation, deltaTime, GetCameraBehaviorParam(NAME_RotationLagSpeed));

        TargetCameraRotation = KismetMath::Lerp(interpResult, DebugViewRotation, GetCameraBehaviorParam(NAME_Override_Debug), true);

        // Step 3: Calculate the Smoothed Pivot Target (Orange Sphere).
        // Get the 3P Pivot Target (Green Sphere) and interpolate using axis independent lag for maximum control.
        const FVector lagSpd(GetCameraBehaviorParam(NAME_PivotLagSpeed_X), GetCameraBehaviorParam(NAME_PivotLagSpeed_Y), GetCameraBehaviorParam(NAME_PivotLagSpeed_Z));

        const FVector axisIndpLag = CameraMgrUtils::CalculateAxisIndependentLag(SmoothedPivotTarget.Location, pivotTarget.Location, TargetCameraRotation, lagSpd, deltaTime);

        SmoothedPivotTarget.Rotation = pivotTarget.Rotation;
        SmoothedPivotTarget.Location = axisIndpLag;
        SmoothedPivotTarget.Scale3D = FVector::OneVector;

        // Step 4: Calculate Pivot Location (BlueSphere). Get the Smoothed
        // Pivot Target and apply local offsets for further camera control.
        PivotLocation = SmoothedPivotTarget.Location + KismetMath::GetForwardVector(SmoothedPivotTarget.Rotator()) * GetCameraBehaviorParam(NAME_PivotOffset_X) +
            KismetMath::GetRightVector(SmoothedPivotTarget.Rotator()) * GetCameraBehaviorParam(NAME_PivotOffset_Y) +
            KismetMath::GetUpVector(SmoothedPivotTarget.Rotator()) * GetCameraBehaviorParam(NAME_PivotOffset_Z);

        // Step 5: Calculate Target Camera Location. Get the Pivot location and apply camera relative offsets.
        TargetCameraLocation = Math::Lerp(PivotLocation + KismetMath::GetForwardVector(TargetCameraRotation) * GetCameraBehaviorParam(NAME_CameraOffset_X) +
                                               KismetMath::GetRightVector(TargetCameraRotation) * GetCameraBehaviorParam(NAME_CameraOffset_Y) +
                                               KismetMath::GetUpVector(TargetCameraRotation) * GetCameraBehaviorParam(NAME_CameraOffset_Z),
                                           pivotTarget.Location + DebugViewOffset,
                                           GetCameraBehaviorParam(NAME_Override_Debug));

        // Step 6: Trace for an object between the camera and character to apply a corrective offset.
        // Trace origins are set within the Character BP via the Camera Interface.
        // Functions like the normal spring arm, but can allow for different trace origins regardless of the pivot
        FVector TraceOrigin;
        float32 TraceRadius;
        // TODO: test
        ECollisionChannel traceChannel = ControlledCharacter.GetThirdPersonTraceParams(TraceOrigin, TraceRadius);

        TArray<AActor> actorsToIgnore;
        actorsToIgnore.Add(this);
        actorsToIgnore.Add(ControlledCharacter);

        FHitResult hitResult;
        const bool bHit = System::SphereTraceSingle(TraceOrigin,
                                                    TargetCameraLocation,
                                                    TraceRadius,
                                                    UCollisionProfile::ConvertToTraceType(traceChannel),
                                                    false,
                                                    actorsToIgnore,
                                                    EDrawDebugTrace::None,
                                                    hitResult,
                                                    true);

        // TODO
        /* if (ALSDebugComponent.isValid() && ALSDebugComponent.GetShowTraces()) {
            UALSDebugComponent::DrawDebugSphereTraceSingle(World,
                                                           TraceOrigin,
                                                           TargetCameraLocation,
                                                           SphereCollisionShape,
                                                           EDrawDebugTrace::ForOneFrame,
                                                           bHit,
                                                           HitResult,
                                                           FLinearColor::Red,
                                                           FLinearColor::Green,
                                                           5.0f);
        } */

        if (hitResult.isValidBlockingHit()) {
            TargetCameraLocation += hitResult.Location - hitResult.TraceEnd;
        }

        // Step 8: Lerp First Person Override and return target camera parameters.
        FTransform targetCameraTransform(TargetCameraRotation, TargetCameraLocation, FVector::OneVector);
        FTransform FPTargetCameraTransform(TargetCameraRotation, FPTarget, FVector::OneVector);

        const FTransform mixedTransform = KismetMath::TLerp(targetCameraTransform, FPTargetCameraTransform, GetCameraBehaviorParam(NAME_Weight_FirstPerson));

        const FTransform targetTransform =
            KismetMath::TLerp(mixedTransform, FTransform(DebugViewRotation, TargetCameraLocation, FVector::OneVector), GetCameraBehaviorParam(NAME_Override_Debug));

        newCameraLocation = targetTransform.Location;
        newCameraRotation = targetTransform.Rotator();
        newCameraFOV = Math::Lerp(TPFOV, FPFOV, GetCameraBehaviorParam(NAME_Weight_FirstPerson));

        return true;
    }
}
