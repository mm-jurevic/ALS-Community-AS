mixin bool isRightClick(FPointerEvent mouseEvent) {
    return mouseEvent.GetEffectingButton() == EKeys::RightMouseButton;
}

mixin bool isLeftClick(FPointerEvent mouseEvent) {
    return mouseEvent.GetEffectingButton() == EKeys::LeftMouseButton;
}