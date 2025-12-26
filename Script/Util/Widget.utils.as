mixin void visible(UWidget self) {
    self.SetVisibility(ESlateVisibility::Visible);
}

mixin void hide(UWidget self) {
    self.SetVisibility(ESlateVisibility::Hidden);
}

mixin void invisibleForHitTest(UWidget self) {
    self.SetVisibility(ESlateVisibility::HitTestInvisible);
}

mixin void visibleOrCollapsed(UWidget self, bool value) {
    self.SetVisibility(value ? ESlateVisibility::Visible : ESlateVisibility::Collapsed);
}

mixin void visibleOrHidden(UWidget self, bool value) {
    self.SetVisibility(value ? ESlateVisibility::Visible : ESlateVisibility::Hidden);
}

mixin void setText(UTextBlock self, int value) {
    self.SetText(FText::AsNumber(value, FNumberFormattingOptions()));
}

mixin const FVector2D getWidgetPosition(UWidget self) {
    const auto geometry = self.GetCachedGeometry();
    FVector2D pixelPosition;
    FVector2D viewportPosition;
    Slate::LocalToViewport(geometry, Slate::GetLocalTopLeft(geometry), pixelPosition, viewportPosition);

    return viewportPosition;
}

mixin const FVector2D getWidgetSize(UWidget self) {
    return self.GetCachedGeometry().LocalSize;
}

mixin TArray<UWidget> GetChildWidgets(UUserWidget self) {
    TArray<UWidget> widgets;
    self.GetAllWidgets(widgets);

    return widgets;
}
