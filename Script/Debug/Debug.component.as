UCLASS(Abstract)
class UDebugComponent : UActorComponent {

    // -------------------- Properties --------------------

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Debug")
    AALSBaseCharacter OwnerCharacter;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Debug")
    bool bSlomo = false;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Debug")
    bool bShowHud = false;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Debug")
    bool bShowCharacterInfo = false;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Debug")
    USkeletalMesh DebugSkeletalMesh = nullptr;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Debug")
    TArray<AALSBaseCharacter> AvailableDebugCharacters;

    UPROPERTY(BlueprintReadOnly, Category = "ALS|Debug")
    AALSBaseCharacter DebugFocusCharacter = nullptr;

    UPROPERTY() TSubclassOf<UUserWidget> HUDWidgetClass;

    UPROPERTY() private FLinearColor SkinColor = FLinearColor(0.761, 0.376, 0.25, 1);
    UPROPERTY() private FLinearColor DefaultColor = FLinearColor(0.259, 0.659, 1, 1);
    UPROPERTY() private FLinearColor GlovesColor = FLinearColor(0.026, 0.026, 0.026, 1);
    UPROPERTY() private FLinearColor ShoesColor = FLinearColor(0.75, 0.75, 0.75, 1);
    UPROPERTY() private FLinearColor PantsColor = FLinearColor(0, 0.5, 0.099, 1);
    UPROPERTY() private FLinearColor ShirtColor = FLinearColor::Black;

    UPROPERTY() private bool bSolidColor = true;
    UPROPERTY() private bool bShoes = true;
    UPROPERTY() private bool bGloves = true;

    UPROPERTY() private int ShirtType = 2; // TODO: mb enum
    UPROPERTY() private int PantsType = 2; // TODO: mb enum

    UPROPERTY() private USoundBase ClickSound;
    UPROPERTY() private TSubclassOf<UOverlayStateSwitcherWidget> OverlayStateSwitcherWidgetClass;

    // -------------------- Variables --------------------

    bool bDebugView = false;
    bool bShowTraces = false;
    bool bShowDebugShapes = false;
    bool bShowLayerColors = false;

    bool bNeedsColorReset = false;
    bool bDebugMeshVisible = false;

    USkeletalMesh DefaultSkeletalMesh = nullptr;

    /// Stores the index, which is used to select the next focused debug ALSBaseCharacter.
    /// If no characters where found during BeginPlay the value should be set to INDEX_NONE.
    int32 FocusedDebugCharacterIndex = -1;

    private UOverlayStateSwitcherWidget OverlaySwitcher = nullptr;

    private bool bOverlayMenuOpen = false;

    // Dynamic materials
    private UMaterialInstanceDynamic Head;
    private UMaterialInstanceDynamic Torso;
    private UMaterialInstanceDynamic Pelvis;
    private UMaterialInstanceDynamic UpperLegs;
    private UMaterialInstanceDynamic LowerLegs;
    private UMaterialInstanceDynamic Feet;
    private UMaterialInstanceDynamic Shoulder_L;
    private UMaterialInstanceDynamic UpperArm_L;
    private UMaterialInstanceDynamic LowerArm_L;
    private UMaterialInstanceDynamic Hand_L;
    private UMaterialInstanceDynamic Shoulder_R;
    private UMaterialInstanceDynamic UpperArm_R;
    private UMaterialInstanceDynamic LowerArm_R;
    private UMaterialInstanceDynamic Hand_R;
    // Colors
    private FLinearColor AdditiveAmount_Color = FLinearColor::Red;
    private FLinearColor OverlayLayerColor = FLinearColor::White;
    private FLinearColor BaseLayerColor = FLinearColor::Black;
    private FLinearColor HandIK_Color = FLinearColor::Green;
    private FLinearColor Hand_Color = FLinearColor(0, 0.667, 1, 1);

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        OwnerCharacter = Cast<AALSBaseCharacter>(GetOwner());
        DebugFocusCharacter = OwnerCharacter;
        if (OwnerCharacter.isValid()) {
            SetDynamicMaterials();
            SetResetColors();
        }
    }

    void OnPlayerControllerInitialized(APlayerController controller) {
        if (controller.isNotValid() || !controller.IsLocalController())
            return;

        WidgetBlueprint::CreateWidget(HUDWidgetClass, controller).AddToViewport();
    }

#if !RELEASE
    UFUNCTION(BlueprintOverride)
    void Tick(float deltaSeconds) {
        if (OwnerCharacter.isNotValid()) {
            return;
        }

        if (bNeedsColorReset) {
            bNeedsColorReset = false;
            SetResetColors();
        }

        if (bShowLayerColors) {
            UpdateColoringSystem();
        } else {
            bNeedsColorReset = true;
        }

        if (bShowDebugShapes) {
            DrawDebugSpheres();

            APlayerController Controller = Cast<APlayerController>(OwnerCharacter.Controller);
            if (Controller.isValid()) {
                AALSCameraManagerAS CamManager = Cast<AALSCameraManagerAS>(Controller.PlayerCameraManager);
                if (CamManager.isValid()) {
                    CamManager.DrawDebugTargets(OwnerCharacter.GetThirdPersonPivotTarget().GetLocation());
                }
            }
        }
    }
#endif

    private void UpdateColoringSystem() {
        if (Head.isNotValid())
            return;

        { // Head
            const auto ovlCol = OverlayLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Head_Add"));
            const auto baseCol = BaseLayerColor.lerp(ovlCol, OwnerCharacter.GetAnimCurveValue(n"Layering_Head"));
            Head.setBaseColor(baseCol);
        }
        { // Torso
            const auto ovlCol = OverlayLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Spine_Add"));
            const auto baseCol = BaseLayerColor.lerp(ovlCol, OwnerCharacter.GetAnimCurveValue(n"Layering_Spine"));
            Torso.setBaseColor(baseCol);
        }
        { // Pelvis
            const auto baseCol = BaseLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Pelvis"));
            Pelvis.setBaseColor(baseCol);
        }
        { // Legs
            const auto baseCol = BaseLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Legs"));
            UpperLegs.setBaseColor(baseCol);
            LowerLegs.setBaseColor(baseCol);
            Feet.setBaseColor(baseCol);
        }
        { // Arm L
            const auto ovlCol = OverlayLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Arm_L_Add"));
            const auto baseCol = BaseLayerColor.lerp(ovlCol, OwnerCharacter.GetAnimCurveValue(n"Layering_Arm_L"));
            Shoulder_L.setBaseColor(baseCol);
            UpperArm_L.setBaseColor(baseCol);
            LowerArm_L.setBaseColor(baseCol);

            const auto col0 = baseCol.lerp(FLinearColor::Black, OwnerCharacter.GetAnimCurveValue(n"Layering_Hand_L"));
            const auto handCol = col0.lerp(HandIK_Color, OwnerCharacter.GetAnimCurveValue(n"Enable_HandIK_L"));
            Hand_L.setBaseColor(handCol);
        }
        { // Arm R
            const auto ovlCol = OverlayLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Arm_R_Add"));
            const auto baseCol = BaseLayerColor.lerp(ovlCol, OwnerCharacter.GetAnimCurveValue(n"Layering_Arm_R"));
            Shoulder_R.setBaseColor(baseCol);
            UpperArm_R.setBaseColor(baseCol);
            LowerArm_R.setBaseColor(baseCol);

            const auto col0 = baseCol.lerp(FLinearColor::Black, OwnerCharacter.GetAnimCurveValue(n"Layering_Hand_R"));
            const auto handCol = col0.lerp(HandIK_Color, OwnerCharacter.GetAnimCurveValue(n"Enable_HandIK_R"));
            Hand_R.setBaseColor(handCol);
        }
    }

    void DrawDebugSpheres() {
        if (System::IsDedicatedServer())
            return;

        auto loc = OwnerCharacter.ActorLocation;
        auto capHalfHeight = OwnerCharacter.CapsuleComponent.ScaledCapsuleHalfHeight;
        auto velRotXVec = OwnerCharacter.LastVelocityRotation.getRotationXVector();
        auto lineStart = loc - FVector(0, 0, capHalfHeight);

        { // Velocity arrow
            auto velocity = OwnerCharacter.Velocity;
            auto isNearZero = velocity.isNearZeroVec();
            auto selectedVector = isNearZero ? velRotXVec : velocity;
            auto normal = selectedVector.NormalUnsafe();

            auto velLength = velocity.length();
            auto maxWalkSpeed = OwnerCharacter.CharacterMovement.MaxWalkSpeed;

            auto arrowLength = KismetMath::MapRangeClamped(velLength, 0, maxWalkSpeed, 50, 75);
            auto lineEnd = lineStart + normal * arrowLength;
            auto color = isNearZero ? FLinearColor(0.25, 0, 0.25, 1) : FLinearColor(1, 0, 1, 1);

            System::DrawDebugArrow(lineStart, lineEnd, 60, color, 0, 5);
        }
        { // Movement Input arrow
            auto acceleration = OwnerCharacter.CharacterMovement.CurrentAcceleration;
            auto isNearZero = acceleration.isNearZeroVec();
            auto selectedVector = isNearZero ? velRotXVec : acceleration;
            auto normal = selectedVector.NormalUnsafe();

            auto accLength = acceleration.length();
            auto maxAcceleration = OwnerCharacter.CharacterMovement.MaxAcceleration;

            auto arrowLength = KismetMath::MapRangeClamped(accLength / maxAcceleration, 0, 1, 50, 75);
            auto lineEnd = lineStart + normal * arrowLength;
            auto color = isNearZero ? FLinearColor(0.25, 0.125, 0, 1) : FLinearColor(1, 0.5, 0, 1);

            System::DrawDebugArrow(lineStart, lineEnd, 50, color, 0, 3);
        }
        { // Target Rotation arrow
            auto lineEnd = lineStart + OwnerCharacter.TargetRotation.getRotationXVector().NormalUnsafe() * 50;
            System::DrawDebugArrow(lineStart, lineEnd, 50, FLinearColor(0, 0.333, 1, 1), 0, 3);
        }
        { // Aiming Rotation cone
            auto origin = OwnerCharacter.Mesh.GetSocketLocation(n"FP_Camera");
            auto direction = OwnerCharacter.ControlRotation.getRotationXVector().NormalUnsafe();
            System::DrawDebugConeInDegrees(origin, direction, 100, 30, 30, 8, FLinearColor(0, 0.5, 1, 1), 0, 0.5);
        }
        { // Capsule
            System::DrawDebugCapsule(loc, capHalfHeight, OwnerCharacter.CapsuleComponent.GetScaledCapsuleRadius(), OwnerCharacter.ActorRotation, FLinearColor::Black, 0, 0.3);
        }
    }

    void SetResetColors() {
        if (Head.isNotValid())
            return;

        if (bSolidColor) {
            Head.setBaseColor(DefaultColor);
            Torso.setBaseColor(DefaultColor);
            Pelvis.setBaseColor(DefaultColor);
            UpperLegs.setBaseColor(DefaultColor);
            LowerLegs.setBaseColor(DefaultColor);
            Feet.setBaseColor(DefaultColor);
            Shoulder_L.setBaseColor(DefaultColor);
            UpperArm_L.setBaseColor(DefaultColor);
            LowerArm_L.setBaseColor(DefaultColor);
            Hand_L.setBaseColor(DefaultColor);
            Shoulder_R.setBaseColor(DefaultColor);
            UpperArm_R.setBaseColor(DefaultColor);
            LowerArm_R.setBaseColor(DefaultColor);
            Hand_R.setBaseColor(DefaultColor);

            return;
        }

        Head.setBaseColor(SkinColor);
        Pelvis.setBaseColor(PantsColor);
        Feet.setBaseColor(bShoes ? ShoesColor : SkinColor);
        Hand_L.setBaseColor(bGloves ? GlovesColor : SkinColor);
        Hand_R.setBaseColor(bGloves ? GlovesColor : SkinColor);

        TArray<UMaterialInstanceDynamic> shirtParts;
        shirtParts.Add(Torso);
        shirtParts.Add(Shoulder_L);
        shirtParts.Add(Shoulder_R);
        shirtParts.Add(UpperArm_L);
        shirtParts.Add(UpperArm_R);
        shirtParts.Add(LowerArm_L);
        shirtParts.Add(LowerArm_R);

        switch (ShirtType) {
        case 0:
            shirtParts.setBaseColor(SkinColor);
            break;
        case 1:
            Torso.setBaseColor(ShirtColor);
            Shoulder_L.setBaseColor(ShirtColor);
            Shoulder_R.setBaseColor(ShirtColor);
            UpperArm_L.setBaseColor(SkinColor);
            UpperArm_R.setBaseColor(SkinColor);
            LowerArm_L.setBaseColor(SkinColor);
            LowerArm_R.setBaseColor(SkinColor);
            break;
        case 2:
            Torso.setBaseColor(ShirtColor);
            Shoulder_L.setBaseColor(ShirtColor);
            Shoulder_R.setBaseColor(ShirtColor);
            UpperArm_L.setBaseColor(ShirtColor);
            UpperArm_R.setBaseColor(ShirtColor);
            LowerArm_L.setBaseColor(SkinColor);
            LowerArm_R.setBaseColor(SkinColor);
            break;
        case 3:
            shirtParts.setBaseColor(ShirtColor);
            break;
        }
        switch (PantsType) {
        case 0:
            UpperLegs.setBaseColor(SkinColor);
            LowerLegs.setBaseColor(SkinColor);
            break;
        case 1:
            UpperLegs.setBaseColor(PantsColor);
            LowerLegs.setBaseColor(SkinColor);
            break;
        case 2:
            UpperLegs.setBaseColor(PantsColor);
            LowerLegs.setBaseColor(PantsColor);
            break;
        }
    }

    private bool IsMeshValid(USkeletalMesh skMesh) {
        // TODO: We may better check if the mesh has all the required material slots,
        // but for simplicity just check if it is the "AnimMan" mesh here.
        return true; // skMesh == AnimName;
    }

    void SetDynamicMaterials() {
        if (OwnerCharacter.isNotValid() || !IsMeshValid(OwnerCharacter.Mesh.GetSkeletalMeshAsset()))
            return;

        auto mesh = OwnerCharacter.Mesh;
        Head = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"Head_MAT"));
        Torso = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"Torso_MAT"));
        Pelvis = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"Pelvis_MAT"));
        UpperLegs = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"UpperLeg_MAT"));
        LowerLegs = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"LowerLeg_MAT"));
        Feet = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"Feet_MAT"));
        Shoulder_L = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"Shoulder_L_MAT"));
        UpperArm_L = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"UpperArm_L_MAT"));
        LowerArm_L = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"LowerArm_L_MAT"));
        Hand_L = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"Hand_L_MAT"));
        Shoulder_R = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"Shoulder_R_MAT"));
        UpperArm_R = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"UpperArm_R_MAT"));
        LowerArm_R = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"LowerArm_R_MAT"));
        Hand_R = mesh.CreateDynamicMaterialInstance(mesh.GetMaterialIndex(n"Hand_R_MAT"));
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleGlobalTimeDilationLocal(float TimeDilation) {
        if (System::IsStandalone()) {
            Gameplay::SetGlobalTimeDilation(TimeDilation);
        }
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleSlomo() {
        bSlomo = !bSlomo;
        ToggleGlobalTimeDilationLocal(bSlomo ? 0.15f : 1.f);
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleHud() {
        bShowHud = !bShowHud;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleDebugView() {
        bDebugView = !bDebugView;

        auto camManager = Cast<AALSCameraManagerAS>(Gameplay::GetPlayerCameraManager(0));
        if (camManager.isValid()) {
            auto cameraBehavior = Cast<UALSPlayerCameraBehaviorAS>(camManager.CameraBehavior.GetAnimInstance());
            if (cameraBehavior.isValid()) {
                cameraBehavior.bDebugView = bDebugView;
            }
        }
    }

    void OpenOverlayMenu(bool bValue) {
        auto controller = Cast<AALSPlayerController>(OwnerCharacter.Controller);
        if (controller.isNotValid())
            return;

        bOverlayMenuOpen = bValue;
        Gameplay::PlaySound2D(ClickSound, 1.25, 1, 0.2);

        if (System::IsStandalone()) {
            Gameplay::SetGlobalTimeDilation(bValue ? 0.35 : 1);
        }

        if (bValue) {
            OverlaySwitcher = Cast<UOverlayStateSwitcherWidget>(WidgetBlueprint::CreateWidget(OverlayStateSwitcherWidgetClass, controller));
            OverlaySwitcher.AddToViewport();
        } else {
            OverlaySwitcher.SelectOverlayState();
            OverlaySwitcher.RemoveFromParent();
        }
    }

    void OverlayMenuCycle(bool bValue) {
        if (!bOverlayMenuOpen)
            return;

        OverlaySwitcher.CycleState(bValue);
        Gameplay::PlaySound2D(ClickSound, 1.25, 1, 0.2);
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleDebugMesh() {
        if (bDebugMeshVisible) {
            OwnerCharacter.SetVisibleMesh(DefaultSkeletalMesh);
        } else {
            DefaultSkeletalMesh = OwnerCharacter.Mesh.GetSkeletalMeshAsset();
            OwnerCharacter.SetVisibleMesh(DebugSkeletalMesh);
        }
        bDebugMeshVisible = !bDebugMeshVisible;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleTraces() {
        bShowTraces = !bShowTraces;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleDebugShapes() {
        bShowDebugShapes = !bShowDebugShapes;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleLayerColors() {
        bShowLayerColors = !bShowLayerColors;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleCharacterInfo() {
        bShowCharacterInfo = !bShowCharacterInfo;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    bool GetDebugView() {
        return bDebugView;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    bool GetShowTraces() {
        return bShowTraces;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    bool GetShowDebugShapes() {
        return bShowDebugShapes;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    bool GetShowLayerColors() {
        return bShowLayerColors;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void FocusedDebugCharacterCycle(bool bValue) {
        // Refresh list, so we can also debug runtime spawned characters & remove despawned characters back
        DetectDebuggableCharactersInWorld();

        if (FocusedDebugCharacterIndex == -1) {
            // Return here as no AALSBaseCharacter where found during call of BeginPlay.
            // Moreover, for safety set also no focused debug character.
            DebugFocusCharacter = nullptr;
            return;
        }

        if (bValue) {
            FocusedDebugCharacterIndex++;
            if (FocusedDebugCharacterIndex >= AvailableDebugCharacters.Num()) {
                FocusedDebugCharacterIndex = 0;
            }
        } else {
            FocusedDebugCharacterIndex--;
            if (FocusedDebugCharacterIndex < 0) {
                FocusedDebugCharacterIndex = AvailableDebugCharacters.Num() - 1;
            }
        }

        DebugFocusCharacter = AvailableDebugCharacters[FocusedDebugCharacterIndex];
    }

    protected void DetectDebuggableCharactersInWorld() {
        // Get all ALSBaseCharacter's, which are currently present to show them later in the ALS HUD for debugging purposes.
        TArray<AActor> AlsBaseCharacters;
        Gameplay::GetAllActorsOfClass(AALSBaseCharacter, AlsBaseCharacters);

        AvailableDebugCharacters.Empty();
        if (AlsBaseCharacters.Num() > 0) {
            AvailableDebugCharacters.Reserve(AlsBaseCharacters.Num());
            for (AActor Character : AlsBaseCharacters) {
                AALSBaseCharacter AlsBaseCharacter = Cast<AALSBaseCharacter>(Character);
                if (AlsBaseCharacter.isValid()) {
                    AvailableDebugCharacters.Add(AlsBaseCharacter);
                }
            }

            FocusedDebugCharacterIndex = AvailableDebugCharacters.FindIndex(DebugFocusCharacter);
            if (FocusedDebugCharacterIndex == -1 && AvailableDebugCharacters.Num() > 0) { // seems to be that this component was not attached to and AALSBaseCharacter,
                // therefore the index will be set to the first element in the array.
                FocusedDebugCharacterIndex = 0;
            }
        }
    }
}
