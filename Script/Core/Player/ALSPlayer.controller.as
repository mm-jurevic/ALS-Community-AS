UCLASS(Abstract)
class AALSPlayerController : APlayerController {

    // -------------------- Properties --------------------

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Input")
    UInputMappingContext DefaultInputMappingContext = nullptr;

    UPROPERTY(EditDefaultsOnly, Category = "ALS|Input")
    UInputMappingContext DebugInputMappingContext = nullptr;

    // -------------------- Variables --------------------

    ACharacter PossessedCharacter;
    AALSCameraManager CameraManager;

    private UEnhancedInputComponent InputComponent;
    private UDebugComponent DebugComp;
    private ULocomotionSystemComponent Locomotion;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void ReceivePossess(APawn PossessedPawn) { PossessedCharacter = Cast<ACharacter>(PossessedPawn); }

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        if (IsLocalController()) {
            PossessedCharacter = Cast<ACharacter>(GetControlledPawn());
            CameraManager = Cast<AALSCameraManager>(PlayerCameraManager);

            if (CameraManager.IsNotValid() || !ensure(CameraManager.IsA(AALSCameraManager))) {
                PrintWarning("`CameraManager` is not an ALS CameraManager");
            }

            DebugComp = UDebugComponent::Get(PossessedCharacter);
            Locomotion = ULocomotionSystemComponent::Get(PossessedCharacter);

            if (PossessedCharacter.IsNotValid()) {
                check(false, "PossessedCharacter invalid");
                return;
            }

            SetupCamera();

            InputComponent = UEnhancedInputComponent::Create(this);
            PushInputComponent(InputComponent);
            SetupInputs();

            BindActions(DefaultInputMappingContext);
            BindActions(DebugInputMappingContext);

            if (DebugComp.IsValid()) {
                DebugComp.OnPlayerControllerInitialized(this);
            }
        }
    }

    protected void BindActions(UInputMappingContext Context) {
        TArray<FEnhancedActionKeyMapping> Mappings = Context.DefaultKeyMappings.Mappings;

        TSet<const UInputAction> UniqueActions;
        for (const auto Keymapping : Mappings) {
            UniqueActions.Add(Keymapping.Action);
        }

        for (const UInputAction UniqueAction : UniqueActions) {
            InputComponent.BindAction(UniqueAction, ETriggerEvent::Triggered, FEnhancedInputActionHandlerDynamicSignature(this, UniqueAction.Name));
        }
    }

    protected void SetupInputs() {
        if (PossessedCharacter.IsNotValid()) {
            check(false, "PossessedCharacter invalid");
            return;
        }

        auto Subsystem = UEnhancedInputLocalPlayerSubsystem::Get(this);
        if (Subsystem.IsNotValid()) {
            check(false, "EnhancedInputLocalPlayerSubsystem invalid");
            return;
        }

        FModifyContextOptions Options;
        Options.bForceImmediately = true;
        Subsystem.AddMappingContext(DefaultInputMappingContext, 1, Options);

        if (DebugComp.IsValid()) {
            // Do only if we have debug component
            Subsystem.AddMappingContext(DebugInputMappingContext, 0, Options);
        }
    }

    protected void SetupCamera() {
        // Call "OnPossess" in Player Camera Manager when possessing a pawn
        if (PossessedCharacter.IsNotValid() || CameraManager.IsNotValid())
            return;

        CameraManager.OnPossess(PossessedCharacter);
    }

    FName GetAssignedKeyNameForAction(FName ActionName) const {
        TArray<FEnhancedActionKeyMapping> Mappings;
        Mappings.Append(DefaultInputMappingContext.DefaultKeyMappings.Mappings);
        Mappings.Append(DebugInputMappingContext.DefaultKeyMappings.Mappings);

        for (const auto Keymapping : Mappings) {
            if (Keymapping.Action.Name == ActionName) {
                return Keymapping.Key.KeyName;
            }
        }

        PrintError(f"[AALSPlayerController] GetAssignedKeyNameForAction | Unknown {ActionName=}");
        return FName("-");
    }

    UFUNCTION()
    void ForwardMovementAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        Locomotion.ForwardMovementAction(Value.Magnitude);
    }

    UFUNCTION()
    void RightMovementAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        Locomotion.RightMovementAction(Value.Magnitude);
    }

    UFUNCTION()
    void CameraUpAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (CameraManager.IsValid()) {
            CameraManager.CameraUpAction(Value.Magnitude);
        }
    }

    UFUNCTION()
    void CameraRightAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (CameraManager.IsValid()) {
            CameraManager.CameraRightAction(Value.Magnitude);
        }
    }

    UFUNCTION()
    void JumpAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) { //
        Locomotion.JumpAction(Value.Get());
    }

    UFUNCTION()
    void SprintAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) { //
        Locomotion.SprintAction(Value.Get());
    }

    UFUNCTION()
    void AimAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) { //
        Locomotion.AimAction(Value.Get());
    }

    UFUNCTION()
    void CameraTapAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (CameraManager.IsValid()) {
            CameraManager.CameraTapAction();
        }
    }

    UFUNCTION()
    void CameraHeldAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (CameraManager.IsValid()) {
            CameraManager.CameraHeldAction();
        }
    }

    UFUNCTION()
    void StanceAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && Locomotion.IsValid()) {
            Locomotion.StanceAction();
        }
    }

    UFUNCTION()
    void RollAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Locomotion.IsValid()) {
            Locomotion.RollAction();
        }
    }

    UFUNCTION()
    void WalkAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get()) {
            Locomotion.WalkAction();
        }
    }

    UFUNCTION()
    void RagdollAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && Locomotion.IsValid()) {
            Locomotion.RagdollAction();
        }
    }

    UFUNCTION()
    void VelocityDirectionAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get()) {
            Locomotion.VelocityDirectionAction();
        }
    }

    UFUNCTION()
    void LookingDirectionAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get()) {
            Locomotion.LookingDirectionAction();
        }
    }

    // Debug actions
    UFUNCTION()
    void DebugToggleHudAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && DebugComp.IsValid()) {
            DebugComp.ToggleHud();
        }
    }

    UFUNCTION()
    void DebugToggleDebugViewAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && DebugComp.IsValid()) {
            DebugComp.ToggleDebugView();
        }
    }

    UFUNCTION()
    void DebugToggleTracesAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && DebugComp.IsValid()) {
            DebugComp.ToggleTraces();
        }
    }

    UFUNCTION()
    void DebugToggleShapesAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && DebugComp.IsValid()) {
            DebugComp.ToggleDebugShapes();
        }
    }

    UFUNCTION()
    void DebugToggleLayerColorsAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && DebugComp.IsValid()) {
            DebugComp.ToggleLayerColors();
        }
    }

    UFUNCTION()
    void DebugToggleCharacterInfoAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && DebugComp.IsValid()) {
            DebugComp.ToggleCharacterInfo();
        }
    }

    UFUNCTION()
    void DebugToggleSlomoAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (Value.Get() && DebugComp.IsValid()) {
            DebugComp.ToggleSlomo();
        }
    }

    UFUNCTION()
    void DebugFocusedCharacterCycleAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (DebugComp.IsValid()) {
            DebugComp.FocusedDebugCharacterCycle(Value.Magnitude > 0);
        }
    }

    UFUNCTION()
    void DebugToggleDebugMeshAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (DebugComp.IsValid()) {
            DebugComp.ToggleDebugMesh();
        }
    }

    UFUNCTION()
    void DebugOpenOverlayMenuAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (DebugComp.IsValid()) {
            DebugComp.OpenOverlayMenu(Value.Get());
        }
    }

    UFUNCTION()
    void DebugOverlayMenuCycleAction(FInputActionValue Value, float32 ElapsedTime, float32 TriggeredTime, const UInputAction SourceAction) {
        if (DebugComp.IsValid()) {
            DebugComp.OverlayMenuCycle(Value.Magnitude > 0);
        }
    }
}
