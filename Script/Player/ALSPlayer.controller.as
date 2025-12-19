UCLASS()
class AALSPlayerController : APlayerController {

    // -------------------- Properties --------------------

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Input")
    UInputMappingContext DefaultInputMappingContext = nullptr;

    UPROPERTY(EditDefaultsOnly, BlueprintReadWrite, Category = "ALS|Input")
    UInputMappingContext DebugInputMappingContext = nullptr;

    // -------------------- Variables --------------------

    /** Main character reference */
    UPROPERTY(BlueprintReadOnly)
    protected AALSBaseCharacter PossessedCharacter = nullptr;

    private UEnhancedInputComponent InputComponent;

    // -------------------- Functions --------------------

    // Standalone
    // > Possess ::   IsLocalController ? true, dedicatedServer ? false
    // > BeginPlay :: IsLocalController ? true, dedicatedServer ? false

    // > Server: BeginPlay ::   IsLocalController ? false, dedicatedServer ? true
    // > Server: Possess ::     IsLocalController ? false, dedicatedServer ? true
    // > Client 1: BeginPlay :: IsLocalController ? true, dedicatedServer ? false

    // > Server: BeginPlay ::   IsLocalController ? false, dedicatedServer ? true
    // > Server: Possess ::     IsLocalController ? false, dedicatedServer ? true
    // > Client 2: BeginPlay :: IsLocalController ? true, dedicatedServer ? false
    UFUNCTION(BlueprintOverride)
    void ReceivePossess(APawn PossessedPawn) {
        Print(f"Possess :: IsLocalController ? {IsLocalController()}, IsLocalPlayerController ? {IsLocalPlayerController()}, dedicatedServer ? {System::IsDedicatedServer()}");
        PossessedCharacter = Cast<AALSBaseCharacter>(PossessedPawn);
    }

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        Print(f"BeginPlay :: IsLocalController ? {IsLocalController()}, IsLocalPlayerController ? {IsLocalPlayerController()}, dedicatedServer ? {System::IsDedicatedServer()}");

        if (IsLocalController()) {
            PossessedCharacter = Cast<AALSBaseCharacter>(GetControlledPawn());

            if (PossessedCharacter.isNotValid()) {
                check(false, "PossessedCharacter invalid");
                return;
            }

            SetupCamera();

            InputComponent = UEnhancedInputComponent::Create(this);
            PushInputComponent(InputComponent);
            SetupInputs();

            BindActions(DefaultInputMappingContext);
            BindActions(DebugInputMappingContext);

            UALSDebugComponent debugComp = UALSDebugComponent::Get(PossessedCharacter);
            if (debugComp.isValid()) {
                debugComp.OnPlayerControllerInitialized(this);
            }
        }
    }

    protected void BindActions(UInputMappingContext context) {
        TArray<FEnhancedActionKeyMapping> mappings = context.DefaultKeyMappings.Mappings;

        TSet<const UInputAction> uniqueActions;
        for (FEnhancedActionKeyMapping keymapping : mappings) {
            uniqueActions.Add(keymapping.Action);
        }

        for (const UInputAction uniqueAction : uniqueActions) {
            InputComponent.BindAction(uniqueAction, ETriggerEvent::Triggered, FEnhancedInputActionHandlerDynamicSignature(this, uniqueAction.Name));
        }
    }

    protected void SetupInputs() {
        if (PossessedCharacter.isNotValid()) {
            check(false, "PossessedCharacter invalid");
            return;
        }

        auto subsystem = UEnhancedInputLocalPlayerSubsystem::Get(this);
        if (subsystem.isNotValid()) {
            check(false, "EnhancedInputLocalPlayerSubsystem invalid");
            return;
        }

        FModifyContextOptions options;
        options.bForceImmediately = true;
        subsystem.AddMappingContext(DefaultInputMappingContext, 1, options);

        auto debugComp = UALSDebugComponent::Get(PossessedCharacter);
        if (debugComp.isValid()) {
            // Do only if we have debug component
            subsystem.AddMappingContext(DebugInputMappingContext, 0, options);
        }
    }

    protected void SetupCamera() {
        // Call "OnPossess" in Player Camera Manager when possessing a pawn
        AALSPlayerCameraManager castedMgr = Cast<AALSPlayerCameraManager>(PlayerCameraManager);
        if (PossessedCharacter.isValid() && castedMgr.isValid()) {
            castedMgr.OnPossess(PossessedCharacter);
        }
    }

    UFUNCTION()
    void ForwardMovementAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.ForwardMovementAction(value.Magnitude);
    }

    UFUNCTION()
    void RightMovementAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.RightMovementAction(value.Magnitude);
    }

    UFUNCTION()
    void CameraUpAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.CameraUpAction(value.Magnitude);
    }

    UFUNCTION()
    void CameraRightAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.CameraRightAction(value.Magnitude);
    }

    UFUNCTION()
    void JumpAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.JumpAction(value.Get());
    }

    UFUNCTION()
    void SprintAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.SprintAction(value.Get());
    }

    UFUNCTION()
    void AimAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.AimAction(value.Get());
    }

    UFUNCTION()
    void CameraTapAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.CameraTapAction();
    }

    UFUNCTION()
    void CameraHeldAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        PossessedCharacter.CameraHeldAction();
    }

    UFUNCTION()
    void StanceAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            PossessedCharacter.StanceAction();
        }
    }

    UFUNCTION()
    void WalkAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            PossessedCharacter.WalkAction();
        }
    }

    UFUNCTION()
    void RagdollAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            PossessedCharacter.RagdollAction();
        }
    }

    UFUNCTION()
    void VelocityDirectionAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            PossessedCharacter.VelocityDirectionAction();
        }
    }

    UFUNCTION()
    void LookingDirectionAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            PossessedCharacter.LookingDirectionAction();
        }
    }

    // Debug actions
    UFUNCTION()
    void DebugToggleHudAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
            if (debugComp.isValid()) {
                debugComp.ToggleHud();
            }
        }
    }

    UFUNCTION()
    void DebugToggleDebugViewAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
            if (debugComp.isValid()) {
                debugComp.ToggleDebugView();
            }
        }
    }

    UFUNCTION()
    void DebugToggleTracesAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
            if (debugComp.isValid()) {
                debugComp.ToggleTraces();
            }
        }
    }

    UFUNCTION()
    void DebugToggleShapesAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
            if (debugComp.isValid()) {
                debugComp.ToggleDebugShapes();
            }
        }
    }

    UFUNCTION()
    void DebugToggleLayerColorsAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
            if (debugComp.isValid()) {
                debugComp.ToggleLayerColors();
            }
        }
    }

    UFUNCTION()
    void DebugToggleCharacterInfoAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
            if (debugComp.isValid()) {
                debugComp.ToggleCharacterInfo();
            }
        }
    }

    UFUNCTION()
    void DebugToggleSlomoAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        if (value.Get()) {
            auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
            if (debugComp.isValid()) {
                debugComp.ToggleSlomo();
            }
        }
    }

    UFUNCTION()
    void DebugFocusedCharacterCycleAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
        if (debugComp.isValid()) {
            debugComp.FocusedDebugCharacterCycle(value.Magnitude > 0);
        }
    }

    UFUNCTION()
    void DebugToggleDebugMeshAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
        if (debugComp.isValid()) {
            debugComp.ToggleDebugMesh();
        }
    }

    UFUNCTION()
    void DebugOpenOverlayMenuAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
        if (debugComp.isValid()) {
            debugComp.OpenOverlayMenu(value.Get());
        }
    }

    UFUNCTION()
    void DebugOverlayMenuCycleAction(FInputActionValue value, float32 elapsedTime, float32 triggeredTime, const UInputAction sourceAction) {
        auto debugComp = PossessedCharacter.GetComponentByClass(UALSDebugComponent);
        if (debugComp.isValid()) {
            debugComp.OverlayMenuCycle(value.Magnitude > 0);
        }
    }
}
