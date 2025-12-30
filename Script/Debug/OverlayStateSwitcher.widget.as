UCLASS(Abstract)
class UOverlayStateSwitcherWidget : UUserWidget {

    access PrivateSet = private, *(readonly);
    access ProtectedHelper = protected;

    // -------------------- Properties --------------------

    UPROPERTY(BindWidget) UCanvasPanel MovablePanel1;
    UPROPERTY(BindWidget) UVerticalBox VerticalBox1;

    UPROPERTY() private TSubclassOf<UOverlayStateButtonWidget> OverlayStateButtonWidgetClass;

    // -------------------- Variables --------------------

    private TWeakObjectPtr<ATempBaseCharacter> Character;
    private TWeakObjectPtr<AALSCameraManagerAS> CameraManager;
    private TArray<FOverlayStateButtonParams> OverlayStateButtons;
    private EALSOverlayState CurrentOverlayState;
    private TArray<EALSOverlayState> OverlayStateEnumEntries;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void Construct() {
        FillInEnumEntries();

        const auto Controller = Cast<AALSPlayerController>(GetOwningPlayer());
        if (Controller.isNotValid())
            return;

        Character = Cast<ATempBaseCharacter>(Controller.ControlledPawn);
        CameraManager = Controller.CameraManager;
        CurrentOverlayState = Character.Get().OverlayState;

        CreateButtons();
        UpdateButtonFocus();
    }

    UFUNCTION(BlueprintOverride)
    void Tick(FGeometry MyGeometry, float InDeltaTime) {
        // TODO: get from certain character
        auto WorldLocation = CameraManager.Get().GetThirdPersonPivotTarget().Location + FVector(0, 0, 100);
        FVector2D ScreenPosition;
        WidgetLayout::ProjectWorldLocationToWidgetPosition(GetOwningPlayer(), WorldLocation, ScreenPosition, false);
        WidgetLayout::SlotAsCanvasSlot(MovablePanel1).SetPosition(ScreenPosition);
    }

    void SelectOverlayState() {
        Character.Get().SetOverlayState(CurrentOverlayState, false);
    }

    void CycleState(bool bUp) {
        const int Num = OverlayStateEnumEntries.Num();
        if (Num == 0)
            return;

        const int CurrentIndex = OverlayStateEnumEntries.FindIndex(CurrentOverlayState);
        if (CurrentIndex == -1)
            return;

        const int Delta = bUp ? -1 : 1;
        const int NewIndex = (CurrentIndex + Delta + Num) % Num;

        CurrentOverlayState = OverlayStateEnumEntries[NewIndex];
        UpdateButtonFocus();
    }

    private void CreateButtons() {
        for (auto Item : OverlayStateEnumEntries) {
            // Get enum name
            FString Left;
            FString Right;
            (f"{Item}").Split("::", Left, Right); // TODO: after moving to EOverlayState, get name from OverlayState namespace

            auto Button = Cast<UOverlayStateButtonWidget>(WidgetBlueprint::CreateWidget(OverlayStateButtonWidgetClass, GetOwningPlayer()));
            Button.Text.SetText(Right.toText());
            VerticalBox1.AddChildToVerticalBox(Button);

            FOverlayStateButtonParams params;
            params.Widget = Button;
            params.State = Item;
            OverlayStateButtons.Add(params);
        }
    }

    private void UpdateButtonFocus() {
        for (auto Item : OverlayStateButtons) {
            if (Item.Widget.isNotValid())
                continue;

            Item.Widget.SetVisualParameters(CurrentOverlayState == Item.State);
        }
    }

    private void FillInEnumEntries() {
        OverlayStateEnumEntries.Empty();
        auto LoadedEnum = Cast<UEnum>(FSoftObjectPath(f"/Script/ALSV4_CPP.EALSOverlayState").ResolveObject());

        // NumEnums() - 1 in order to not generate an entry for EState_Max
        for (uint8 i = 0; i < uint8(LoadedEnum.NumEnums() - 1); i++) {
            OverlayStateEnumEntries.Add(EALSOverlayState(i));
        }
    }
}

struct FOverlayStateButtonParams {
    UOverlayStateButtonWidget Widget;
    EALSOverlayState State;
}
