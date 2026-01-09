class UDebugComponent : UActorComponent {

    access PrivateSet = private, *(readonly);

    default bReplicates = true;

    // -------------------- Properties --------------------

    UPROPERTY(Category = "ALS")
    private USkeletalMesh DebugSkeletalMesh;

    UPROPERTY(Category = "ALS")
    private USoundBase ClickSound;

    UPROPERTY(Category = "ALS")
    private TSubclassOf<UUserWidget> HUDWidgetClass;

    UPROPERTY(Category = "ALS")
    private TSubclassOf<UOverlayStateSwitcherWidget> OverlayStateSwitcherWidgetClass;

    UPROPERTY(Replicated, ReplicationCondition = SkipOwner, ReplicatedUsing = OnRep_VisibleMesh, Category = "ALS")
    private USkeletalMesh VisibleMesh = nullptr;

    UPROPERTY(meta = (EditCondition = "!bRandomColors && !bRandomClothes", EditConditionHides), Category = "ALS")
    private bool bSolidColor = false;

    UPROPERTY(meta = (EditCondition = "!bSolidColor && !bRandomClothes", EditConditionHides), Category = "ALS")
    private bool bRandomColors = false;

    UPROPERTY(meta = (EditCondition = "!bSolidColor && !bRandomColors", EditConditionHides), Category = "ALS")
    private bool bRandomClothes = false;

    UPROPERTY(Category = "ALS")
    private FLinearColor DefaultColor = FLinearColor(0.259, 0.659, 1, 1);

    UPROPERTY(Category = "ALS")
    private FDataTableRowHandle ClothModel;

    UPROPERTY(Category = "ALS")
    private bool bRandomRotationMode = false;

    UPROPERTY(Category = "ALS")
    private bool bRandomOverlayMode = false;

    // -------------------- Variables --------------------

    ACharacter DebugFocusCharacter;

    private ACharacter OwnerCharacter;
    private ULocomotionSystemComponent LocomotionComponent;
    private AALSCameraManager CameraManager;
    private TArray<ACharacter> AvailableDebugCharacters;

    private bool bSlomo = false;
    private bool bShowHud = false;
    private bool bShowCharacterInfo = false;
    private bool bDebugView = false;
    access: PrivateSet bool bShowTraces = false;
    private bool bShowDebugShapes = false;
    private bool bShowLayerColors = false;
    private bool bNeedsColorReset = false;
    private bool bDebugMeshVisible = false;
    private bool bOverlayMenuOpen = false;

    /// Stores the index, which is used to select the next focused debug ALSBaseCharacter.
    /// If no characters where found during BeginPlay the value should be set to INDEX_NONE.
    private int32 FocusedDebugCharacterIndex = -1;

    private UOverlayStateSwitcherWidget OverlaySwitcher;
    private USkeletalMesh DefaultSkeletalMesh;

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
        OwnerCharacter = Cast<ACharacter>(GetOwner());
        LocomotionComponent = ULocomotionSystemComponent::Get(GetOwner());
        DebugFocusCharacter = OwnerCharacter;
        APlayerController Controller = Cast<APlayerController>(OwnerCharacter.Controller);
        if (Controller.isValid()) {
            CameraManager = Cast<AALSCameraManager>(Controller.PlayerCameraManager);
        }

        if (OwnerCharacter.isValid()) {
            SetDynamicMaterials();
            SetResetColors();

            if (bRandomRotationMode) {
                LocomotionComponent.SetRotationMode(EALSRotationMode(Math::RandRange(0, int(EALSRotationMode::Aiming))));
            }
            if (bRandomOverlayMode) {
                LocomotionComponent.SetOverlayState(EALSOverlayState(Math::RandRange(0, int(EALSOverlayState::Barrel))));
            }
        }
    }

    void OnPlayerControllerInitialized(APlayerController Controller) {
        if (Controller.isNotValid() || !Controller.IsLocalController())
            return;

        WidgetBlueprint::CreateWidget(HUDWidgetClass, Controller).AddToViewport();
    }

#if !RELEASE
    UFUNCTION(BlueprintOverride)
    void Tick(float DeltaSeconds) {
        if (OwnerCharacter.isNotValid()) {
            return;
        }

        if (bNeedsColorReset) {
            bNeedsColorReset = false;
            SetResetColors();
        }

        if (bShowLayerColors) {
            UpdateColoringSystem();
        }

        if (bShowDebugShapes) {
            DrawDebugSpheres();
            DrawDebugCameraTargets();
        }
    }
#endif

    private void UpdateColoringSystem() {
        if (Head.isNotValid())
            return;

        { // Head
            const auto OvlCol = OverlayLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Head_Add"));
            const auto BaseCol = BaseLayerColor.lerp(OvlCol, OwnerCharacter.GetAnimCurveValue(n"Layering_Head"));
            Head.setBaseColor(BaseCol);
        }
        { // Torso
            const auto OvlCol = OverlayLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Spine_Add"));
            const auto BaseCol = BaseLayerColor.lerp(OvlCol, OwnerCharacter.GetAnimCurveValue(n"Layering_Spine"));
            Torso.setBaseColor(BaseCol);
        }
        { // Pelvis
            const auto BaseCol = BaseLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Pelvis"));
            Pelvis.setBaseColor(BaseCol);
        }
        { // Legs
            const auto BaseCol = BaseLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Legs"));
            UpperLegs.setBaseColor(BaseCol);
            LowerLegs.setBaseColor(BaseCol);
            Feet.setBaseColor(BaseCol);
        }
        { // Arm L
            const auto OvlCol = OverlayLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Arm_L_Add"));
            const auto BaseCol = BaseLayerColor.lerp(OvlCol, OwnerCharacter.GetAnimCurveValue(n"Layering_Arm_L"));
            Shoulder_L.setBaseColor(BaseCol);
            UpperArm_L.setBaseColor(BaseCol);
            LowerArm_L.setBaseColor(BaseCol);

            const auto Col0 = BaseCol.lerp(FLinearColor::Black, OwnerCharacter.GetAnimCurveValue(n"Layering_Hand_L"));
            const auto HandCol = Col0.lerp(HandIK_Color, OwnerCharacter.GetAnimCurveValue(n"Enable_HandIK_L"));
            Hand_L.setBaseColor(HandCol);
        }
        { // Arm R
            const auto OvlCol = OverlayLayerColor.lerp(AdditiveAmount_Color, OwnerCharacter.GetAnimCurveValue(n"Layering_Arm_R_Add"));
            const auto BaseCol = BaseLayerColor.lerp(OvlCol, OwnerCharacter.GetAnimCurveValue(n"Layering_Arm_R"));
            Shoulder_R.setBaseColor(BaseCol);
            UpperArm_R.setBaseColor(BaseCol);
            LowerArm_R.setBaseColor(BaseCol);

            const auto Col0 = BaseCol.lerp(FLinearColor::Black, OwnerCharacter.GetAnimCurveValue(n"Layering_Hand_R"));
            const auto HandCol = Col0.lerp(HandIK_Color, OwnerCharacter.GetAnimCurveValue(n"Enable_HandIK_R"));
            Hand_R.setBaseColor(HandCol);
        }
    }

    void DrawDebugSpheres() {
        if (System::IsDedicatedServer())
            return;

        auto Loc = OwnerCharacter.ActorLocation;
        auto CapHalfHeight = OwnerCharacter.CapsuleComponent.ScaledCapsuleHalfHeight;
        auto VelRotXVec = LocomotionComponent.GetLastVelocityRotation().getRotationXVector();
        auto LineStart = Loc - FVector(0, 0, CapHalfHeight);

        { // Velocity arrow
            auto Velocity = OwnerCharacter.Velocity;
            auto bIsNearZero = Velocity.isNearZeroVec();
            auto SelectedVector = bIsNearZero ? VelRotXVec : Velocity;
            auto Normal = SelectedVector.GetUnsafeNormal();

            auto VelLength = Velocity.length();
            auto MaxWalkSpeed = OwnerCharacter.CharacterMovement.MaxWalkSpeed;

            auto ArrowLength = Math::GetMappedRangeValueClamped(FVector2D(0, MaxWalkSpeed), FVector2D(50, 75), VelLength);
            auto LineEnd = LineStart + Normal * ArrowLength;
            auto Color = bIsNearZero ? FLinearColor(0.25, 0, 0.25, 1) : FLinearColor(1, 0, 1, 1);

            System::DrawDebugArrow(LineStart, LineEnd, 60, Color, 0, 5);
        }
        { // Movement Input arrow
            auto Acceleration = OwnerCharacter.CharacterMovement.CurrentAcceleration;
            auto bIsNearZero = Acceleration.isNearZeroVec();
            auto SelectedVector = bIsNearZero ? VelRotXVec : Acceleration;
            auto Normal = SelectedVector.GetUnsafeNormal();

            auto AccLength = Acceleration.length();
            auto MaxAcceleration = OwnerCharacter.CharacterMovement.MaxAcceleration;

            auto ArrowLength = Math::GetMappedRangeValueClamped(FVector2D(0, 1), FVector2D(50, 75), AccLength / MaxAcceleration);
            auto LineEnd = LineStart + Normal * ArrowLength;
            auto Color = bIsNearZero ? FLinearColor(0.25, 0.125, 0, 1) : FLinearColor(1, 0.5, 0, 1);

            System::DrawDebugArrow(LineStart, LineEnd, 50, Color, 0, 3);
        }
        { // Target Rotation arrow
            auto LineEnd = LineStart + LocomotionComponent.GetTargetRotation().getRotationXVector().GetUnsafeNormal() * 50;
            System::DrawDebugArrow(LineStart, LineEnd, 50, FLinearColor(0, 0.333, 1, 1), 0, 3);
        }
        { // Aiming Rotation cone
            auto Origin = OwnerCharacter.Mesh.GetSocketLocation(n"FP_Camera");
            auto Direction = OwnerCharacter.ControlRotation.getRotationXVector().GetUnsafeNormal();
            System::DrawDebugConeInDegrees(Origin, Direction, 100, 30, 30, 8, FLinearColor(0, 0.5, 1, 1), 0, 0.5);
        }
        { // Capsule
            System::DrawDebugCapsule(Loc, CapHalfHeight, OwnerCharacter.CapsuleComponent.GetScaledCapsuleRadius(), OwnerCharacter.ActorRotation, FLinearColor::Black, 0, 0.3);
        }
    }
    void DrawDebugCameraTargets() {
        if (!System::IsDedicatedServer() && CameraManager.isValid()) {
            FVector PivotTargetLocation = CameraManager.GetThirdPersonPivotTarget().GetLocation();
            System::DrawDebugSphere(PivotTargetLocation, 16, 8, FLinearColor::Green, 0, 0.5);
            System::DrawDebugSphere(CameraManager.SmoothedPivotTarget.Location, 16, 8, FLinearColor(1, 0.167, 0, 1), 0, 0.5);
            System::DrawDebugSphere(CameraManager.PivotLocation, 16, 8, FLinearColor(0, 0.667, 1, 1), 0, 0.5);
            System::DrawDebugLine(CameraManager.SmoothedPivotTarget.Location, PivotTargetLocation, FLinearColor(1, 0.167, 0, 1), 0, 1);
            System::DrawDebugLine(CameraManager.PivotLocation, CameraManager.SmoothedPivotTarget.Location, FLinearColor(0, 0.667, 1, 1), 0, 1);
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

        // TODO: replicate colors
        FLinearColor SkinColor = DefaultColor;
        FLinearColor PantsColor = DefaultColor;
        FLinearColor ShoesColor = DefaultColor;
        FLinearColor GlovesColor = DefaultColor;
        FLinearColor ShirtColor = DefaultColor;
        bool bShoes = true;
        bool bGloves = true;
        int ShirtType = 3;
        int PantsType = 2;

        if (bRandomColors) {
            SkinColor = FLinearColor::MakeRandomColor();
            PantsColor = FLinearColor::MakeRandomColor();
            ShoesColor = FLinearColor::MakeRandomColor();
            GlovesColor = FLinearColor::MakeRandomColor();
            ShirtColor = FLinearColor::MakeRandomColor();
            bShoes = Math::RandBool();
            bGloves = Math::RandBool();
            ShirtType = Math::RandRange(1, 3);
            PantsType = Math::RandRange(1, 2);

        } else if (!ClothModel.IsNull()) {
            FDebugClothTableRow OutRow;
            bool bFound = false;
            if (bRandomClothes) {
                TArray<FDebugClothTableRow> AllRows;
                ClothModel.DataTable.GetAllRows(AllRows);
                if (!AllRows.IsEmpty()) {
                    OutRow = AllRows[Math::RandRange(0, AllRows.Num() - 1)];
                    bFound = true;
                }
            } else {
                bFound = ClothModel.DataTable.FindRow(ClothModel.RowName, OutRow);
            }
            if (bFound) {
                SkinColor = OutRow.SkinColor;
                PantsColor = OutRow.PantsColor;
                ShoesColor = OutRow.ShoesColor;
                GlovesColor = OutRow.GlovesColor;
                ShirtColor = OutRow.ShirtColor;
                bShoes = OutRow.bShoes;
                bGloves = OutRow.bGloves;
                ShirtType = OutRow.ShirtType;
                PantsType = OutRow.PantsType;
            }
        }

        Head.setBaseColor(SkinColor);
        Pelvis.setBaseColor(PantsColor);
        Feet.setBaseColor(bShoes ? ShoesColor : SkinColor);
        Hand_L.setBaseColor(bGloves ? GlovesColor : SkinColor);
        Hand_R.setBaseColor(bGloves ? GlovesColor : SkinColor);

        TArray<UMaterialInstanceDynamic> ShirtParts;
        ShirtParts.Add(Torso);
        ShirtParts.Add(Shoulder_L);
        ShirtParts.Add(Shoulder_R);
        ShirtParts.Add(UpperArm_L);
        ShirtParts.Add(UpperArm_R);
        ShirtParts.Add(LowerArm_L);
        ShirtParts.Add(LowerArm_R);

        switch (ShirtType) {
        case 0:
            ShirtParts.setBaseColor(SkinColor);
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
            ShirtParts.setBaseColor(ShirtColor);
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

    void SetDynamicMaterials() {
        if (OwnerCharacter.isNotValid())
            return;

        auto Mesh = OwnerCharacter.Mesh;
        Head = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"Head_MAT"));
        Torso = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"Torso_MAT"));
        Pelvis = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"Pelvis_MAT"));
        UpperLegs = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"UpperLeg_MAT"));
        LowerLegs = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"LowerLeg_MAT"));
        Feet = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"Feet_MAT"));
        Shoulder_L = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"Shoulder_L_MAT"));
        UpperArm_L = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"UpperArm_L_MAT"));
        LowerArm_L = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"LowerArm_L_MAT"));
        Hand_L = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"Hand_L_MAT"));
        Shoulder_R = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"Shoulder_R_MAT"));
        UpperArm_R = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"UpperArm_R_MAT"));
        LowerArm_R = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"LowerArm_R_MAT"));
        Hand_R = Mesh.CreateDynamicMaterialInstance(Mesh.GetMaterialIndex(n"Hand_R_MAT"));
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
    void ToggleHud() { bShowHud = !bShowHud; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleDebugView() {
        bDebugView = !bDebugView;

        auto CamManager = Cast<AALSCameraManager>(Gameplay::GetPlayerCameraManager(0));
        if (CamManager.isValid()) {
            auto CameraBehavior = Cast<UALSPlayerCameraBehavior>(CamManager.CameraBehavior.GetAnimInstance());
            if (CameraBehavior.isValid()) {
                CameraBehavior.bDebugView = bDebugView;
            }
        }
    }

    void OpenOverlayMenu(bool bValue) {
        auto Controller = Cast<AALSPlayerController>(OwnerCharacter.Controller);
        if (Controller.isNotValid())
            return;

        if (!LocomotionComponent.HasOverlayComponent()) {
            if (bValue)
                Print("[DebugComponent::OpenOverlayMenu] `OverlayComponent` not found", 3, FLinearColor::DPink);
            return;
        }

        bOverlayMenuOpen = bValue;
        Gameplay::PlaySound2D(ClickSound, 1.25, 1, 0.2);

        if (System::IsStandalone()) {
            Gameplay::SetGlobalTimeDilation(bValue ? 0.35 : 1);
        }

        if (bValue) {
            OverlaySwitcher = Cast<UOverlayStateSwitcherWidget>(WidgetBlueprint::CreateWidget(OverlayStateSwitcherWidgetClass, Controller));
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

    void ToggleDebugMesh() {
        if (bDebugMeshVisible) {
            SetVisibleMesh(DefaultSkeletalMesh);
        } else {
            DefaultSkeletalMesh = OwnerCharacter.Mesh.GetSkeletalMeshAsset();
            SetVisibleMesh(DebugSkeletalMesh);
        }
        bDebugMeshVisible = !bDebugMeshVisible;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleTraces() { bShowTraces = !bShowTraces; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleDebugShapes() { bShowDebugShapes = !bShowDebugShapes; }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleLayerColors() {
        bShowLayerColors = !bShowLayerColors;
        if (!bShowLayerColors) {
            bNeedsColorReset = true;
        }
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void ToggleCharacterInfo() { bShowCharacterInfo = !bShowCharacterInfo; }

    FDebugParams GetCurrentDebugParams() const {
        FDebugParams Result;
        Result.DebugFocusCharacter = DebugFocusCharacter;
        Result.bSlomo = bSlomo;
        Result.bShowHud = bShowHud;
        Result.bShowCharacterInfo = bShowCharacterInfo;
        Result.bDebugView = bDebugView;
        Result.bShowTraces = bShowTraces;
        Result.bShowDebugShapes = bShowDebugShapes;
        Result.bShowLayerColors = bShowLayerColors;

        return Result;
    }

    UFUNCTION(BlueprintCallable, Category = "ALS|Debug")
    void FocusedDebugCharacterCycle(bool bValue) {
        // Refresh list, so we can also debug runtime spawned characters & remove despawned characters back
        DetectDebuggableCharactersInWorld();

        if (FocusedDebugCharacterIndex == -1) {
            // Return here as no ACharacter where found during call of BeginPlay.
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
        Gameplay::GetAllActorsOfClass(ACharacter, AlsBaseCharacters);

        AvailableDebugCharacters.Empty();
        if (AlsBaseCharacters.Num() > 0) {
            AvailableDebugCharacters.Reserve(AlsBaseCharacters.Num());
            for (AActor Character : AlsBaseCharacters) {
                auto AlsBaseCharacter = Cast<ACharacter>(Character);
                if (AlsBaseCharacter.isValid()) {
                    AvailableDebugCharacters.Add(AlsBaseCharacter);
                }
            }

            FocusedDebugCharacterIndex = AvailableDebugCharacters.FindIndex(DebugFocusCharacter);
            if (FocusedDebugCharacterIndex == -1 && AvailableDebugCharacters.Num() > 0) { // seems to be that this component was not attached to and ACharacter,
                // therefore the index will be set to the first element in the array.
                FocusedDebugCharacterIndex = 0;
            }
        }
    }

    private void SetVisibleMesh(USkeletalMesh NewVisibleMesh) {
        if (VisibleMesh != NewVisibleMesh) {
            VisibleMesh = NewVisibleMesh;
            OnVisibleMeshChanged();

            if (OwnerCharacter.GetLocalRole() != ENetRole::ROLE_Authority) {
                Server_SetVisibleMesh(NewVisibleMesh);
            }
        }
    }

    UFUNCTION(Server)
    private void Server_SetVisibleMesh(USkeletalMesh NewVisibleMesh) { SetVisibleMesh(NewVisibleMesh); }

    private void OnVisibleMeshChanged() {
        // Update the Skeletal Mesh before we update materials and anim bp variables
        OwnerCharacter.Mesh.SetSkeletalMeshAsset(VisibleMesh);

        // Reset materials to their new mesh defaults
        if (OwnerCharacter.Mesh != nullptr) {
            for (int32 MaterialIndex = 0; MaterialIndex < OwnerCharacter.Mesh.GetNumMaterials(); ++MaterialIndex) {
                OwnerCharacter.Mesh.SetMaterial(MaterialIndex, nullptr);
            }
        }
    }

    UFUNCTION()
    private void OnRep_VisibleMesh(const USkeletalMesh PreviousSkeletalMesh) { OnVisibleMeshChanged(); }
}
