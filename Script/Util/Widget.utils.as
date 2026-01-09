mixin void VisibleOrHidden(UWidget Self, bool bValue) {
    Self.SetVisibility(bValue ? ESlateVisibility::Visible : ESlateVisibility::Hidden);
}