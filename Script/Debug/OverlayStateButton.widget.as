UCLASS(Abstract)
class UOverlayStateButtonWidget : UUserWidget {

    access PrivateSet = private, *(readonly);
    access ProtectedHelper = protected;

    // -------------------- Properties --------------------

    UPROPERTY(BindWidget) UTextBlock Text;
    UPROPERTY(BindWidget) UImage Background;

    UPROPERTY() private FLinearColor BackgroundSelectedColor = FLinearColor::White;
    UPROPERTY() private FLinearColor BackgroundUnSelectedColor = FLinearColor(0, 0, 0, 0.25);
    UPROPERTY() private FSlateColor TextSelectedColor = FSlateColor(FLinearColor(0.052, 0.052, 0.052, 1));
    UPROPERTY() private FSlateColor TextUnSelectedColor = FSlateColor(FLinearColor::White);

    // -------------------- Helpers --------------------

    // -------------------- Variables --------------------

    // -------------------- Defaults --------------------

    // -------------------- Functions --------------------

    void SetVisualParameters(bool bSelected) {
        Background.SetColorAndOpacity(bSelected ? BackgroundSelectedColor : BackgroundUnSelectedColor);
        Text.SetColorAndOpacity(bSelected ? TextSelectedColor : TextUnSelectedColor);
    }

    // -------------------- Proxy functions --------------------
}
