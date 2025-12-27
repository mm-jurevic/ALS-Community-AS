mixin void visible(UWidget Self) {
    Self.SetVisibility(ESlateVisibility::Visible);
}

mixin void hide(UWidget Self) {
    Self.SetVisibility(ESlateVisibility::Hidden);
}

mixin void invisibleForHitTest(UWidget Self) {
    Self.SetVisibility(ESlateVisibility::HitTestInvisible);
}

mixin void visibleOrCollapsed(UWidget Self, bool Value) {
    Self.SetVisibility(Value ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
}

mixin void visibleOrHidden(UWidget Self, bool Value) {
    Self.SetVisibility(Value ? ESlateVisibility::Visible : ESlateVisibility::Hidden);
}

mixin void setText(UTextBlock Self, int Value) {
    Self.SetText(FText::AsNumber(Value, FNumberFormattingOptions()));
}

mixin const FVector2D getWidgetPosition(UWidget Self) {
    const auto geometry = Self.GetCachedGeometry();
    FVector2D PixelPosition;
    FVector2D ViewportPosition;
    Slate::LocalToViewport(geometry, Slate::GetLocalTopLeft(geometry), PixelPosition, ViewportPosition);

    return ViewportPosition;
}

mixin const FVector2D getWidgetSize(UWidget Self) {
    return Self.GetCachedGeometry().LocalSize;
}

mixin TArray<UWidget> GetChildWidgets(UUserWidget Self) {
    TArray<UWidget> Widgets;
    Self.GetAllWidgets(Widgets);

    return Widgets;
}
