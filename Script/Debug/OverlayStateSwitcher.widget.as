UCLASS(Abstract)
class UOverlayStateSwitcherWidget : UUserWidget {

    // -------------------- Properties --------------------

    UPROPERTY(BindWidget) UCanvasPanel MovablePanel1;
    UPROPERTY(BindWidget) UVerticalBox VerticalBox1;

    UPROPERTY() private TSubclassOf<UOverlayStateButtonWidget> OverlayStateButtonWidgetClass;

    // -------------------- Variables --------------------

    private TWeakObjectPtr<ULocomotionSystemComponent> LocomotionComponent;
    private TWeakObjectPtr<UDebugComponent> DebugComponent;
    private TWeakObjectPtr<AALSCameraManager> CameraManager;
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

        LocomotionComponent = ULocomotionSystemComponent::Get(Controller.ControlledPawn);
        DebugComponent = UDebugComponent::Get(Controller.ControlledPawn);
        CameraManager = Controller.CameraManager;
        CurrentOverlayState = LocomotionComponent.IsValid() ? LocomotionComponent.Get().GetOverlayState() : EALSOverlayState::Default;

        CreateButtons();
        UpdateButtonFocus();
    }

    UFUNCTION(BlueprintOverride)
    void Tick(FGeometry MyGeometry, float InDeltaTime) {
        auto WorldLocation = GetThirdPersonPivotTarget(DebugComponent.Get().DebugFocusCharacter).Location + FVector(0, 0, 100);
        FVector2D ScreenPosition;
        WidgetLayout::ProjectWorldLocationToWidgetPosition(GetOwningPlayer(), WorldLocation, ScreenPosition, false);
        WidgetLayout::SlotAsCanvasSlot(MovablePanel1).SetPosition(ScreenPosition);
    }

    void SelectOverlayState() {
        if (LocomotionComponent.IsValid()) {
            LocomotionComponent.Get().SetOverlayState(CurrentOverlayState);
        }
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
            auto Button = Cast<UOverlayStateButtonWidget>(WidgetBlueprint::CreateWidget(OverlayStateButtonWidgetClass, GetOwningPlayer()));
            Button.Text.SetText(f"{Item :n}".toText());
            VerticalBox1.AddChildToVerticalBox(Button);

            FOverlayStateButtonParams Params;
            Params.Widget = Button;
            Params.State = Item;
            OverlayStateButtons.Add(Params);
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

    private FTransform GetThirdPersonPivotTarget(ACharacter Character) const {
        return FTransform(InRotation = Character.GetActorRotation(),
                          InTranslation = (Character.Mesh.GetSocketLocation(n"Head") + Character.Mesh.GetSocketLocation(n"root")) / 2.0,
                          InScale3D = FVector::OneVector);
    }
}

struct FOverlayStateButtonParams {
    UOverlayStateButtonWidget Widget;
    EALSOverlayState State;
}
