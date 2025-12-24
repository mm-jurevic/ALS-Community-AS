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

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void Construct() {
        const auto controller = Cast<AALSPlayerController>(GetOwningPlayer());
        if (controller.isNotValid())
            return;

        if (controller.PossessedCharacter.isNotValid())
            return;

        DebugComponent = UDebugComponent::Get(controller.PossessedCharacter);

        TextBlock_ShowHUD.SetText(controller.GetAssignedKeyNameForAction(n"DebugToggleHudAction").toText());
        TextBlock_DebugShapes.SetText(controller.GetAssignedKeyNameForAction(n"DebugToggleShapesAction").toText());
        TextBlock_DebugView.SetText(controller.GetAssignedKeyNameForAction(n"DebugToggleDebugViewAction").toText());
        TextBlock_LayerColors.SetText(controller.GetAssignedKeyNameForAction(n"DebugToggleLayerColorsAction").toText());
        TextBlock_ShowTraces.SetText(controller.GetAssignedKeyNameForAction(n"DebugToggleTracesAction").toText());
        TextBlock_ToggleSlomo.SetText(controller.GetAssignedKeyNameForAction(n"DebugToggleSlomoAction").toText());
    }

    UFUNCTION(BlueprintOverride)
    void Tick(FGeometry myGeometry, float inDeltaTime) {
        DebugParams = DebugComponent.Get().GetCurrentDebugParams();

        const auto characterInfoVisible = GetCharacterInfoVisibility() == ESlateVisibility::Visible;
        MovablePanels.visibleOrHidden(characterInfoVisible);

        if (characterInfoVisible && DebugParams.DebugFocusCharacter.IsValid()) {
            const auto worldLocation = DebugParams.DebugFocusCharacter.Get().GetThirdPersonPivotTarget().Location + FVector(0, 0, 100);
            FVector2D screenPosition;
            WidgetLayout::ProjectWorldLocationToWidgetPosition(GetOwningPlayer(), worldLocation, screenPosition, bPlayerViewportRelative = false);
            WidgetLayout::SlotAsCanvasSlot(MovablePanels).SetPosition(screenPosition);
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

        FText curveNames;
        FText curveValues;
        GetAnimCurveNamesAndValues(curveNames, curveValues);
        TextBlock_CurveNames.SetText(curveNames);
        TextBlock_CurveValues.SetText(curveValues);

        auto characterName = FString();
        if (DebugParams.DebugFocusCharacter.IsValid()) {
            characterName = DebugParams.DebugFocusCharacter.Get().GetActorNameOrLabel();
        } else {
            characterName = "No Valid Character Selected";
        }
        TextBlock_CharacterName.SetText(characterName.toText());
    }

    private ESlateVisibility GetCharacterInfoVisibility() const {
        if (!DebugParams.DebugFocusCharacter.IsValid())
            return ESlateVisibility::Hidden;

        return DebugParams.bShowCharacterInfo ? ESlateVisibility::Visible : ESlateVisibility::Hidden;
    }

    private FText GetCharacterStates() const {
        if (!DebugParams.bShowCharacterInfo || !DebugParams.DebugFocusCharacter.IsValid())
            return FText();

        const auto character = DebugParams.DebugFocusCharacter.Get();
        const auto statsString = f"{character.CharacterMovement.MovementMode :n}\n{character.MovementState :n}\n{character.MovementAction :n}\n{character.RotationMode :n}\n{character.Gait :n}\n{character.Stance :n}\n{character.ViewMode :n}\n{character.OverlayState :n}";

        return statsString.toText();
    }

    private void GetAnimCurveNamesAndValues(FText& outNames, FText& outValues) {
        if (!DebugParams.DebugFocusCharacter.IsValid()) {
            outNames = "No Character focused".toText();
            return;
        }

        const auto animInstance = DebugParams.DebugFocusCharacter.Get().Mesh.AnimInstance;
        if (animInstance.isNotValid()) {
            outNames = "No Anim Instance".toText();
            return;
        }

        TArray<FName> names;
        animInstance.GetActiveCurveNames(EAnimCurveType::AttributeCurve, names);

        FString curveNames;
        FString curveValues;
        for (auto it : names) {
            curveNames += it + "\n";
            curveValues = curveValues + animInstance.GetCurveValue(it) + "\n";
        }

        outNames = curveNames.toText();
        outValues = curveValues.toText();
    }
}
