UCLASS(Abstract)
class UDebugHUDWidget : UUserWidget {

    access PrivateSet = private, *(readonly);
    access ProtectedHelper = protected;

    // -------------------- Properties --------------------

    UPROPERTY(BindWidget) UTextBlock TextBlock_ShowHUD;
    UPROPERTY(BindWidget) UTextBlock TextBlock_ToggleSlomo;
    UPROPERTY(BindWidget) UTextBlock TextBlock_ShowTraces;
    UPROPERTY(BindWidget) UTextBlock TextBlock_ShowCharacterInfo;
    UPROPERTY(BindWidget) UTextBlock TextBlock_LayerColors;
    UPROPERTY(BindWidget) UTextBlock TextBlock_DebugView;
    UPROPERTY(BindWidget) UTextBlock TextBlock_DebugShapes;
    UPROPERTY(BindWidget) UTextBlock TextBlock_CharacterName;
    UPROPERTY(BindWidget) UTextBlock TextBlock_Prev;
    UPROPERTY(BindWidget) UTextBlock TextBlock_Next;
    UPROPERTY(BindWidget) UTextBlock TextBlock_State;
    UPROPERTY(BindWidget) UTextBlock TextBlock_CurveNames;
    UPROPERTY(BindWidget) UTextBlock TextBlock_CurveValues;
    UPROPERTY(BindWidget) UCanvasPanel MovablePanels;
    UPROPERTY(BindWidget) UCanvasPanel DebugPanel;
    UPROPERTY(BindWidget) UCanvasPanel ControlsPanel;
    UPROPERTY() FSlateColor EnabledColor;
    UPROPERTY() FSlateColor DisabledColor;

    // -------------------- Variables --------------------

    private DebugParams DebugParams;

    private TWeakObjectPtr<UDebugComponent> DebugComponent;
    private TWeakObjectPtr<AALSCameraManagerAS> CameraManager;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void Construct() {
        const auto Controller = Cast<AALSPlayerController>(GetOwningPlayer());
        if (Controller.isNotValid())
            return;

        if (Controller.PossessedCharacter.isNotValid())
            return;

        // TODO: get ControllerPawn (no cast needed)
        DebugComponent = UDebugComponent::Get(Controller.PossessedCharacter);
        CameraManager = Controller.CameraManager;

        TextBlock_ShowHUD.SetText(Controller.GetAssignedKeyNameForAction(n"DebugToggleHudAction").toText());
        TextBlock_DebugShapes.SetText(Controller.GetAssignedKeyNameForAction(n"DebugToggleShapesAction").toText());
        TextBlock_DebugView.SetText(Controller.GetAssignedKeyNameForAction(n"DebugToggleDebugViewAction").toText());
        TextBlock_LayerColors.SetText(Controller.GetAssignedKeyNameForAction(n"DebugToggleLayerColorsAction").toText());
        TextBlock_ShowTraces.SetText(Controller.GetAssignedKeyNameForAction(n"DebugToggleTracesAction").toText());
        TextBlock_ToggleSlomo.SetText(Controller.GetAssignedKeyNameForAction(n"DebugToggleSlomoAction").toText());
    }

    UFUNCTION(BlueprintOverride)
    void Tick(FGeometry MyGeometry, float InDeltaTime) {
        DebugParams = DebugComponent.Get().GetCurrentDebugParams();

        const auto bCharacterInfoVisible = GetCharacterInfoVisibility() == ESlateVisibility::Visible;
        MovablePanels.visibleOrHidden(bCharacterInfoVisible);

        if (bCharacterInfoVisible && DebugParams.DebugFocusCharacter.IsValid() && CameraManager.IsValid()) {
            // TODO: get from certain character
            const auto WorldLocation = CameraManager.Get().GetThirdPersonPivotTarget().Location + FVector(0, 0, 100);
            FVector2D ScreenPosition;
            WidgetLayout::ProjectWorldLocationToWidgetPosition(GetOwningPlayer(), WorldLocation, ScreenPosition, bPlayerViewportRelative = false);
            WidgetLayout::SlotAsCanvasSlot(MovablePanels).SetPosition(ScreenPosition);
        }

        DebugPanel.visibleOrHidden(DebugParams.bShowHud);
        ControlsPanel.visibleOrHidden(DebugParams.bShowHud);
        TextBlock_ShowHUD.SetColorAndOpacity(DebugParams.bShowHud ? EnabledColor : DisabledColor);
        TextBlock_ToggleSlomo.SetColorAndOpacity(DebugParams.bSlomo ? EnabledColor : DisabledColor);
        TextBlock_DebugView.SetColorAndOpacity(DebugParams.bDebugView ? EnabledColor : DisabledColor);
        TextBlock_ShowTraces.SetColorAndOpacity(DebugParams.bShowTraces ? EnabledColor : DisabledColor);
        TextBlock_DebugShapes.SetColorAndOpacity(DebugParams.bShowDebugShapes ? EnabledColor : DisabledColor);
        TextBlock_LayerColors.SetColorAndOpacity(DebugParams.bShowLayerColors ? EnabledColor : DisabledColor);
        TextBlock_ShowCharacterInfo.SetColorAndOpacity(DebugParams.bShowCharacterInfo ? EnabledColor : DisabledColor);
        TextBlock_Prev.SetColorAndOpacity(DebugParams.bShowCharacterInfo ? EnabledColor : DisabledColor);
        TextBlock_Next.SetColorAndOpacity(DebugParams.bShowCharacterInfo ? EnabledColor : DisabledColor);
        TextBlock_State.SetText(GetCharacterStates());

        FText CurveNames;
        FText CurveValues;
        GetAnimCurveNamesAndValues(CurveNames, CurveValues);
        TextBlock_CurveNames.SetText(CurveNames);
        TextBlock_CurveValues.SetText(CurveValues);

        auto CharacterName = FString();
        if (DebugParams.DebugFocusCharacter.IsValid()) {
            CharacterName = DebugParams.DebugFocusCharacter.Get().GetActorNameOrLabel();
        } else {
            CharacterName = "No Valid Character Selected";
        }
        TextBlock_CharacterName.SetText(CharacterName.toText());
    }

    private ESlateVisibility GetCharacterInfoVisibility() const {
        if (!DebugParams.DebugFocusCharacter.IsValid())
            return ESlateVisibility::Hidden;

        return DebugParams.bShowCharacterInfo ? ESlateVisibility::Visible : ESlateVisibility::Hidden;
    }

    private FText GetCharacterStates() const {
        if (!DebugParams.bShowCharacterInfo || !DebugParams.DebugFocusCharacter.IsValid())
            return FText();

        const auto Character = DebugParams.DebugFocusCharacter.Get();
        const auto LocomotionComp = ULocomotionSystemComponent::Get(Character);
        const auto StatsString = f"{LocomotionComp.GetMovementMode() :n}\n{LocomotionComp.GetMovementState() :n}\n{LocomotionComp.GetMovementAction() :n}\n{LocomotionComp.GetRotationMode() :n}\n{LocomotionComp.GetGait() :n}\n{LocomotionComp.GetStance() :n}\n{LocomotionComp.GetViewMode() :n}\n{Character.LocomotionSystemComp.GetOverlayState() :n}";

        return StatsString.toText();
    }

    private void GetAnimCurveNamesAndValues(FText& OutNames, FText& OutValues) {
        if (!DebugParams.DebugFocusCharacter.IsValid()) {
            OutNames = "No Character focused".toText();
            return;
        }

        const auto AnimInstance = DebugParams.DebugFocusCharacter.Get().Mesh.AnimInstance;
        if (AnimInstance.isNotValid()) {
            OutNames = "No Anim Instance".toText();
            return;
        }

        TArray<FName> Names;
        AnimInstance.GetActiveCurveNames(EAnimCurveType::AttributeCurve, Names);

        FString CurveNames;
        FString CurveValues;
        for (auto it : Names) {
            CurveNames += it + "\n";
            CurveValues = CurveValues + AnimInstance.GetCurveValue(it) + "\n";
        }

        OutNames = CurveNames.toText();
        OutValues = CurveValues.toText();
    }
}
