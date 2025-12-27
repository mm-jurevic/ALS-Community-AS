mixin bool isRightClick(FPointerEvent MouseEvent) { return MouseEvent.GetEffectingButton() == EKeys::RightMouseButton; }
mixin bool isLeftClick(FPointerEvent MouseEvent) { return MouseEvent.GetEffectingButton() == EKeys::LeftMouseButton; }
