UCLASS(Abstract)
class UOverlayStateSwitcherWidget : UUserWidget {

    access PrivateSet = private, *(readonly);
    access ProtectedHelper = protected;

    // -------------------- Properties --------------------

    UPROPERTY(BindWidget)
    UCanvasPanel MovablePanel1;

    UPROPERTY(BindWidget)
    UVerticalBox VerticalBox1;

    UPROPERTY() private TSubclassOf<UOverlayStateButtonWidget> OverlayStateButtonWidgetClass;

    // -------------------- Helpers --------------------

    // -------------------- Variables --------------------

    private TWeakObjectPtr<AALSBaseCharacter> Character;
    private TArray<FOverlayStateButtonParams> OverlayStateButtons;
    private EALSOverlayState CurrentOverlayState;
    private TArray<EALSOverlayState> OverlayStateEnumEntries;

    // -------------------- Defaults --------------------

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void Construct() {
        Character = Cast<AALSBaseCharacter>(GetOwningPlayer().ControlledPawn);
        CurrentOverlayState = Character.Get().OverlayState;
        CreateButtons();
        UpdateButtonFocus();

        // Fill in enum entries;
        // TODO test
        OverlayStateEnumEntries.Empty();
        auto loadedEnum = Cast<UEnum>(FSoftObjectPath(f"/Script/ALSV4_CPP.EALSOverlayState").ResolveObject());

        // NumEnums() - 1 in order to not generate an entry for EState_Max
        for (uint8 i = 0; i < uint8(loadedEnum.NumEnums() - 1); i++) {
            OverlayStateEnumEntries.Add(EALSOverlayState(i));
        }
    }

    UFUNCTION(BlueprintOverride)
    void Tick(FGeometry myGeometry, float inDeltaTime) {
        auto worldLocation = Character.Get().GetThirdPersonPivotTarget().Location + FVector(0, 0, 100);
        FVector2D screenPosition;
        WidgetLayout::ProjectWorldLocationToWidgetPosition(GetOwningPlayer(), worldLocation, screenPosition, false);
        WidgetLayout::SlotAsCanvasSlot(MovablePanel1).SetPosition(screenPosition);
    }

    void SelectOverlayState() {
        Character.Get().SetOverlayState(CurrentOverlayState, false);
    }

    void CycleState(bool bUp) {
        const int num = OverlayStateEnumEntries.Num();
        if (num == 0)
            return;

        const int currentIndex = OverlayStateEnumEntries.FindIndex(CurrentOverlayState);
        if (currentIndex == -1)
            return;

        const int delta = bUp ? 1 : -1;
        const int newIndex = (currentIndex + delta + num) % num;

        CurrentOverlayState = OverlayStateEnumEntries[newIndex];
        UpdateButtonFocus();
    }

    private void CreateButtons() {
        for (auto item : OverlayStateEnumEntries) {
            auto button = Cast<UOverlayStateButtonWidget>(WidgetBlueprint::CreateWidget(OverlayStateButtonWidgetClass, GetOwningPlayer()));
            // TODO test
            button.Text.SetText((f"{item}").toText());
            VerticalBox1.AddChildToVerticalBox(button);

            FOverlayStateButtonParams params;
            params.Widget = button;
            params.State = item;
            OverlayStateButtons.Add(params);
        }
    }

    private void UpdateButtonFocus() {
        for (auto item : OverlayStateButtons) {
            if (item.Widget.isNotValid())
                continue;

            item.Widget.SetVisualParameters(CurrentOverlayState == item.State);
        }
    }

    // -------------------- Proxy functions --------------------
}

struct FOverlayStateButtonParams {
    UOverlayStateButtonWidget Widget;
    EALSOverlayState State;
}